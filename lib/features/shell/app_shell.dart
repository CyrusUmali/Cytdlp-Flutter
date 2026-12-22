import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/download_controller.dart';
import '../../controllers/history_controller.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/log.dart';
import '../../core/utils/snack.dart';
import '../../core/utils/youtube_url.dart';
import '../../data/models/history_item.dart';
import '../../data/ytdlp_service.dart';
import '../../widgets/nb_bottom_nav.dart';
import '../../widgets/nb_top_bar.dart';
import '../downloads/downloads_screen.dart';
import '../home/home_screen.dart';

/// Top bar + two tabs (GRAB / DOWNLOADS). Owns the controllers and
/// routes shared links and menu actions.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.theme});
  final ThemeController theme;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  late final HistoryController _history = HistoryController();
  late final DownloadController _downloads = DownloadController(_history);
  final ValueNotifier<String?> _sharedUrl = ValueNotifier<String?>(null);
  StreamSubscription<Map<String, dynamic>>? _sub;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _history.load();

    _downloads.onDone = _onDone;
    _downloads.onError = (message, _) {
      if (mounted) showSnack(context, message);
    };

    _sub = YtDlp.events.listen((e) {
      if (e['type'] == 'incoming') _handleIncoming(e['text'] as String);
    });
    // A link shared before Dart was listening (cold start).
    YtDlp.takePending().then((t) {
      if (t != null) _handleIncoming(t);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _downloads.dispose();
    _history.dispose();
    _sharedUrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The popup may have added downloads while we were in the background.
    if (state == AppLifecycleState.resumed) _history.load();
  }

  void _onDone(HistoryItem item) {
    if (!mounted) return;
    showSnack(
      context,
      'SAVED → Downloads/Cytdlp',
      actionLabel: 'VIEW',
      onAction: () => setState(() => _index = 1),
    );
  }

  void _handleIncoming(String text) {
    final url = extractYoutubeUrl(text);
    if (url == null) {
      if (mounted) showSnack(context, 'That is not a YouTube link');
      return;
    }
    setState(() => _index = 0);
    // Toggle through null so sharing the same link twice still fires.
    _sharedUrl.value = null;
    _sharedUrl.value = url;
  }

  Future<void> _onMenu(String action) async {
    switch (action) {
      case 'update':
        showSnack(context, 'Updating yt-dlp…');
        try {
          final result = await YtDlp.update();
          final version = await YtDlp.version();
          if (mounted) showSnack(context, 'yt-dlp $version ($result)');
        } on PlatformException catch (e) {
          logError('update', e);
          if (mounted) showSnack(context, 'Update failed: ${e.message}');
        }
      case 'bubble':
        try {
          final r = await YtDlp.startBubble();
          if (r == 'need_overlay_permission' && mounted) {
            showSnack(context,
                'Allow "Display over other apps" for Cytdlp, then start the bubble again');
          }
        } on PlatformException catch (e) {
          logError('bubble', e);
          if (mounted) showSnack(context, e.message ?? 'Could not start bubble');
        }
      case 'bubble_off':
        await YtDlp.stopBubble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            NbTopBar(theme: widget.theme, onMenu: _onMenu),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  HomeScreen(downloads: _downloads, sharedUrl: _sharedUrl),
                  DownloadsScreen(
                    history: _history,
                    onGoHome: () => setState(() => _index = 0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _downloads,
        builder: (context, _) => NbBottomNav(
          index: _index,
          downloading: _downloads.isRunning,
          onChanged: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
