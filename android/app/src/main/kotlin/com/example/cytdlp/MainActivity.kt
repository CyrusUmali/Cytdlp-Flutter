package com.example.cytdlp

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Toast
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.provider.MediaStore
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors

open class MainActivity : FlutterActivity() {

    private val main = Handler(Looper.getMainLooper())
    private val pool = Executors.newCachedThreadPool()
    private val ready = CountDownLatch(1)
    @Volatile private var initError: String? = null
    @Volatile private var sink: EventChannel.EventSink? = null
    @Volatile private var pendingText: String? = null

    companion object {
        const val ACTION_CHECK_CLIPBOARD = "com.example.cytdlp.CHECK_CLIPBOARD"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(i: Intent?) {
        when {
            i?.action == Intent.ACTION_SEND && i.type == "text/plain" -> {
                val t = i.getStringExtra(Intent.EXTRA_TEXT) ?: return
                // Dart already listening -> push now; otherwise keep it for takePending.
                if (sink != null) emit(mapOf("type" to "incoming", "text" to t)) else pendingText = t
            }
            i?.action == ACTION_CHECK_CLIPBOARD -> emit(mapOf("type" to "check_clipboard"))
        }
    }

    private fun emit(map: Map<String, Any?>) = main.post { sink?.success(map) }

    /** Run [block] off the UI thread once yt-dlp is initialised, and reply with its value. */
    private fun bg(result: MethodChannel.Result, block: () -> Any?) = pool.execute {
        try {
            ready.await()
            initError?.let { throw RuntimeException(it) }
            val r = block()
            main.post { result.success(r) }
        } catch (e: Exception) {
            Log.e("cytdlp", "method failed: ${e.message}", e)
            main.post { result.error("ERR", e.message, Log.getStackTraceString(e)) }
        }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)

        // Unpack bundled Python/yt-dlp/ffmpeg once, in the background.
        pool.execute {
            try {
                YoutubeDL.getInstance().init(application)
                FFmpeg.getInstance().init(application)
            } catch (e: Exception) {
                Log.e("cytdlp", "yt-dlp init failed", e)
                initError = "yt-dlp init failed: ${e.message}"
            } finally {
                ready.countDown()
            }
        }

        val messenger = engine.dartExecutor.binaryMessenger

        EventChannel(messenger, "cytdlp/events").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, events: EventChannel.EventSink) { sink = events }
            override fun onCancel(args: Any?) { sink = null }
        })

        MethodChannel(messenger, "cytdlp/methods").setMethodCallHandler { call, result ->
            when (call.method) {

                "info" -> bg(result) {
                    val i = YoutubeDL.getInstance().getInfo(call.argument<String>("url")!!)
                    mapOf(
                        "title" to i.title,
                        "thumbnail" to i.thumbnail,
                        "duration" to i.duration,
                        "channel" to i.uploader,
                        "formats" to (i.formats ?: emptyList()).map { f ->
                            mapOf(
                                "format_id" to f.formatId,
                                "ext" to f.ext,
                                "height" to f.height,
                                "fps" to f.fps,
                                "abr" to f.abr,
                                "tbr" to f.tbr,
                                "vcodec" to f.vcodec,
                                "acodec" to f.acodec,
                            )
                        }
                    )
                }

                "download" -> {
                    val id = call.argument<String>("id")!!
                    val url = call.argument<String>("url")!!
                    val format = call.argument<String>("format")!!
                    val audio = call.argument<Boolean>("audio") ?: false
                    result.success(null)            // progress/done/error arrive via the event channel
                    pool.execute { runDownload(id, url, format, audio) }
                }

                "cancel" -> {
                    YoutubeDL.destroyProcessById(call.argument<String>("id")!!)
                    result.success(null)
                }

                "version" -> bg(result) { YoutubeDL.version(application) ?: "unknown" }

                "update" -> bg(result) {
                    // On some library versions the enum is UpdateChannel._STABLE – adjust if it doesn't compile.
                    val status = YoutubeDL.getInstance()
                        .updateYoutubeDL(application, YoutubeDL.UpdateChannel.STABLE)
                    status?.toString() ?: "up to date"
                }

                "exists" -> bg(result) {
                    try {
                        contentResolver.openFileDescriptor(Uri.parse(call.argument<String>("uri")!!), "r")?.close()
                        true
                    } catch (e: Exception) { false }
                }

                "deleteFile" -> bg(result) {
                    contentResolver.delete(Uri.parse(call.argument<String>("uri")!!), null, null) > 0
                }

                "open" -> {
                    try {
                        val intent = Intent(Intent.ACTION_VIEW)
                            .setDataAndType(Uri.parse(call.argument<String>("uri")!!), call.argument<String>("mime"))
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: ActivityNotFoundException) {
                        result.error("NO_APP", "No app can open this file", null)
                    }
                }

                "closeSelf" -> {
                    call.argument<String>("toast")?.let {
                        Toast.makeText(applicationContext, it, Toast.LENGTH_SHORT).show()
                    }
                    result.success(null)
                    finishAndRemoveTask()
                }

                "hideSelf" -> {
                    result.success(null)
                    moveTaskToBack(true)
                }

                "takePending" -> {
                    result.success(pendingText)
                    pendingText = null
                }

                "startBubble" -> {
                    if (!Settings.canDrawOverlays(this)) {
                        startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")))
                        result.success("need_overlay_permission")
                    } else {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                            PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
                        }
                        startForegroundService(Intent(this, BubbleService::class.java))
                        result.success("started")
                    }
                }

                "stopBubble" -> {
                    stopService(Intent(this, BubbleService::class.java))
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun runDownload(id: String, url: String, format: String, audio: Boolean) {
        val tmp = File(getExternalFilesDir(null), "dl/$id").apply { mkdirs() }
        try {
            ready.await()
            initError?.let { throw RuntimeException(it) }

            val req = YoutubeDLRequest(url).apply {
                addOption("--no-playlist")
                addOption("-f", format)
                addOption("-o", "${tmp.absolutePath}/%(title)s.%(ext)s")
                addOption("--windows-filenames")
                addOption("--trim-filenames", "150")
                addOption("--newline")
                if (audio) {
                    addOption("-x")
                    addOption("--audio-format", "mp3")
                } else {
                    addOption("--merge-output-format", "mp4")
                }
            }

            YoutubeDL.getInstance().execute(req, id) { progress, eta, line ->
                if (progress >= 0f) {
                    emit(mapOf("id" to id, "type" to "progress",
                               "pct" to progress.toDouble(), "eta" to eta))
                } else {
                    Log.d("cytdlp", line)   // merger / extractor / postprocessor lines
                }
            }

            // Each job has its own temp dir; the result is the newest finished file in it.
            val partial = Regex("""\.f\d+\.\w+$""")
            val file = tmp.listFiles()
                ?.filter { it.isFile && !it.name.endsWith(".part") && !it.name.endsWith(".ytdl") &&
                           !it.name.endsWith(".temp") && !partial.containsMatchIn(it.name) }
                ?.maxByOrNull { it.lastModified() }
                ?: throw RuntimeException("Output file not found after download.")

            emit(mapOf("id" to id, "type" to "progress", "pct" to 100.0, "eta" to 0L))
            val mime = if (audio) "audio/mpeg" else "video/mp4"
            val uri = publishToDownloads(file, mime)

            emit(mapOf("id" to id, "type" to "done", "uri" to uri,
                       "name" to file.name, "size" to file.length()))
        } catch (e: Exception) {
            Log.e("cytdlp", "download failed: ${e.message}", e)
            emit(mapOf("id" to id, "type" to "error",
                       "message" to (e.message ?: "Download failed"),
                       "details" to Log.getStackTraceString(e)))
        } finally {
            tmp.deleteRecursively()
        }
    }

    /** Copy into the public Downloads/Cytdlp folder via MediaStore (no storage permission needed). */
    private fun publishToDownloads(src: File, mime: String): String {
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, src.name)
            put(MediaStore.Downloads.MIME_TYPE, mime)
            put(MediaStore.Downloads.RELATIVE_PATH, "Download/Cytdlp")
        }
        val uri = contentResolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
            ?: throw RuntimeException("Could not create file in Downloads")
        contentResolver.openOutputStream(uri)!!.use { out ->
            src.inputStream().use { it.copyTo(out) }
        }
        return uri.toString()
    }
}