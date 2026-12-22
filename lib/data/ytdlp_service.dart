import 'package:flutter/services.dart';

import 'models/video_info.dart';

/// Thin wrapper around the Kotlin side (youtubedl-android).
class YtDlp {
  YtDlp._();

  static const _m = MethodChannel('cytdlp/methods');
  static const _e = EventChannel('cytdlp/events');

  /// Progress / done / error / incoming-link events. Filter by `id` or `type`.
  static final Stream<Map<String, dynamic>> events = _e
      .receiveBroadcastStream()
      .map((e) => Map<String, dynamic>.from(e as Map));

  // ── info & download ────────────────────────────────────────────────────────
  static Future<VideoInfo> info(String url) async {
    final m = Map<String, dynamic>.from(
        await _m.invokeMethod('info', {'url': url}) as Map);

    final heights = <int>{};
    final abrs = <int>{};
    for (final raw in (m['formats'] as List? ?? const [])) {
      final f = Map<String, dynamic>.from(raw as Map);
      final v = (f['vcodec'] as String?) ?? 'none';
      final a = (f['acodec'] as String?) ?? 'none';
      final h = (f['height'] as num?)?.toInt() ?? 0;
      final abr = (f['abr'] as num?)?.toInt() ?? 0;
      if (v != 'none' && h > 0) heights.add(h);
      if (a != 'none' && v == 'none' && abr > 0) abrs.add(abr);
    }

    return VideoInfo(
      url: url,
      title: (m['title'] as String?) ?? 'Untitled',
      channel: m['channel'] as String?,
      thumbnail: m['thumbnail'] as String?,
      duration: (m['duration'] as num?)?.toInt(),
      heights: heights.toList()..sort((a, b) => b.compareTo(a)),
      abrs: abrs.toList()..sort((a, b) => b.compareTo(a)),
    );
  }

  /// yt-dlp `-f` selector for the chosen quality.
  static String formatSpec({required bool audio, int? height, int? abr}) {
    if (audio) {
      return abr != null ? 'bestaudio[abr<=$abr]/bestaudio/best' : 'bestaudio/best';
    }
    return height != null
        ? 'bestvideo[height<=$height]+bestaudio/bestvideo+bestaudio/best'
        : 'bestvideo+bestaudio/best';
  }

  static Future<void> download({
    required String id,
    required String url,
    required String format,
    required bool audio,
  }) =>
      _m.invokeMethod(
          'download', {'id': id, 'url': url, 'format': format, 'audio': audio});

  static Future<void> cancel(String id) => _m.invokeMethod('cancel', {'id': id});

  // ── files ──────────────────────────────────────────────────────────────────
  static Future<bool> exists(String uri) async =>
      (await _m.invokeMethod('exists', {'uri': uri})) as bool;

  static Future<bool> deleteFile(String uri) async =>
      (await _m.invokeMethod('deleteFile', {'uri': uri})) as bool;

  static Future<void> open(String uri, {required bool audio}) => _m.invokeMethod(
      'open', {'uri': uri, 'mime': audio ? 'audio/mpeg' : 'video/mp4'});

  // ── yt-dlp maintenance ─────────────────────────────────────────────────────
  static Future<String> version() async =>
      (await _m.invokeMethod('version')) as String;

  static Future<String> update() async =>
      (await _m.invokeMethod('update')) as String;

  // ── share / bubble / popup ─────────────────────────────────────────────────
  /// Text shared into the app (Share -> Cytdlp) before Dart was listening.
  static Future<String?> takePending() async =>
      (await _m.invokeMethod('takePending')) as String?;

  /// Returns 'started' or 'need_overlay_permission'.
  static Future<String> startBubble() async =>
      (await _m.invokeMethod('startBubble')) as String;

  static Future<void> stopBubble() => _m.invokeMethod('stopBubble');

  /// Popup only: close the popup (optionally showing a toast first).
  static Future<void> closeSelf({String? toast}) =>
      _m.invokeMethod('closeSelf', {'toast': toast});

  /// Popup only: move to the background but keep the download running.
  static Future<void> hideSelf() => _m.invokeMethod('hideSelf');
}
