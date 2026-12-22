import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/utils/log.dart';
import '../data/models/download_choice.dart';
import '../data/models/history_item.dart';
import '../data/models/video_info.dart';
import '../data/ytdlp_service.dart';
import 'history_controller.dart';

/// Runs one download at a time and exposes its progress.
/// Used by both the main app and the popup.
class DownloadController extends ChangeNotifier {
  DownloadController(this._history) {
    _sub = YtDlp.events.listen(_onEvent);
  }

  final HistoryController _history;
  late final StreamSubscription<Map<String, dynamic>> _sub;

  /// Called after the file is saved and added to history.
  void Function(HistoryItem item)? onDone;

  /// Called when starting or running a download fails.
  void Function(String message, Object? details)? onError;

  String? _jobId;
  VideoInfo? _info;
  bool _audio = false;
  double _pct = 0;
  int _eta = 0;

  bool get isRunning => _jobId != null;
  String get title => _info?.title ?? '';
  double get pct => _pct;
  int get eta => _eta;

  Future<bool> start(DownloadChoice c) async {
    if (isRunning) {
      onError?.call('A download is already running', null);
      return false;
    }
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _jobId = id;
    _info = c.info;
    _audio = c.audio;
    _pct = 0;
    _eta = 0;
    notifyListeners();

    try {
      await YtDlp.download(
        id: id,
        url: c.info.url,
        format: YtDlp.formatSpec(audio: c.audio, height: c.height, abr: c.abr),
        audio: c.audio,
      );
      return true;
    } on PlatformException catch (e) {
      logError('download start', e);
      _jobId = null;
      notifyListeners();
      onError?.call(e.message ?? 'Could not start download', e.details);
      return false;
    }
  }

  Future<void> cancel() async {
    final id = _jobId;
    if (id != null) await YtDlp.cancel(id);
  }

  Future<void> _onEvent(Map<String, dynamic> e) async {
    final id = e['id'];
    if (id == null || id != _jobId) return;

    switch (e['type']) {
      case 'progress':
        _pct = (e['pct'] as num).toDouble().clamp(0.0, 100.0).toDouble();
        _eta = (e['eta'] as num?)?.toInt() ?? 0;
        notifyListeners();
      case 'done':
        {
          final info = _info!;
          final item = HistoryItem(
            id: id as String,
            title: info.title,
            channel: info.channel,
            thumbnail: info.thumbnail,
            duration: info.duration,
            uri: e['uri'] as String,
            name: e['name'] as String,
            size: (e['size'] as num).toInt(),
            isAudio: _audio,
          );
          _jobId = null;
          notifyListeners();
          await _history.add(item);
          onDone?.call(item);
        }
      case 'error':
        {
          final msg = e['message'] as String? ?? 'Download failed';
          logError('download', msg, e['details']);
          _jobId = null;
          notifyListeners();
          onError?.call(msg, e['details']);
        }
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
