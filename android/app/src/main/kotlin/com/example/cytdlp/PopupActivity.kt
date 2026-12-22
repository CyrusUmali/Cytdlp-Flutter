package com.example.cytdlp

import io.flutter.embedding.android.FlutterActivityLaunchConfigs

/**
 * Translucent popup shown over whatever app is in front. It reuses all of MainActivity's
 * channels (yt-dlp, downloads, history) but starts Dart at `popupMain` instead of `main`.
 */
class PopupActivity : MainActivity() {

    override fun getDartEntrypointFunctionName(): String = "popupMain"

    override fun getBackgroundMode(): FlutterActivityLaunchConfigs.BackgroundMode =
        FlutterActivityLaunchConfigs.BackgroundMode.transparent
}