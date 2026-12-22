import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/download_controller.dart';
import '../../controllers/history_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/nb_text.dart';
import '../../core/utils/youtube_url.dart';
import '../../data/models/download_choice.dart';
import '../../data/ytdlp_service.dart';
import '../../widgets/nb_button.dart';
import '../../widgets/nb_card.dart';
import '../../widgets/progress_card.dart';
import 'options_sheet.dart';

/// Shown by PopupActivity when the floating bubble is tapped.
/// Reads the clipboard, offers the options sheet, then shows progress.
class PopupPage extends StatefulWidget {
  const PopupPage({super.key});

  @override
  State<PopupPage> createState() => _PopupPageState();
}

class _PopupPageState extends State<PopupPage> {
  late final HistoryController _history = HistoryController();
  late final DownloadController _downloads = DownloadController(_history);
  StreamSubscription<Map<String, dynamic>>? _sub;

  bool _busy = false; // sheet open or download running
  bool _hidden = false; // moved to background while downloading
  String? _message;

  @override
  void initState() {
    super.initState();

    _downloads.onDone = (_) {
      _busy = false;
      YtDlp.closeSelf(toast: 'Saved to Downloads/Cytdlp');
    };
    _downloads.onError = (message, _) {
      _busy = false;
      if (_hidden) {
        YtDlp.closeSelf(toast: 'Download failed');
      } else if (mounted) {
        setState(() => _message = message);
      }
    };

    _sub = YtDlp.events.listen((e) {
      if (e['type'] == 'check_clipboard') {
        // Bubble tapped again while this popup is alive.
        _hidden = false;
        if (!_busy) Future.delayed(const Duration(milliseconds: 300), _begin);
      }
    });

    // Give Android a moment to focus this window so the clipboard is readable.
    Future.delayed(const Duration(milliseconds: 350), _begin);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _downloads.dispose();
    _history.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    if (!mounted || _busy) return;
    _busy = true;
    setState(() => _message = null);

    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final url = extractYoutubeUrl(data?.text ?? '');

    if (url == null) {
      setState(() => _message = 'No YouTube link in the clipboard');
      _busy = false;
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (mounted && !_busy && !_downloads.isRunning) YtDlp.closeSelf();
      });
      return;
    }

    final choice = await showModalBottomSheet<DownloadChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => OptionsSheet(url: url),
    );

    if (choice == null) {
      _busy = false;
      YtDlp.closeSelf();
      return;
    }
    final started = await _downloads.start(choice);
    if (!started) _busy = false;
  }

  void _dismiss() {
    if (_downloads.isRunning) {
      _hide();
    } else {
      YtDlp.closeSelf();
    }
  }

  void _hide() {
    _hidden = true;
    YtDlp.hideSelf();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismiss,
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListenableBuilder(
                listenable: _downloads,
                builder: (context, _) => _card(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final c = context.nb;

    if (_downloads.isRunning) {
      return GestureDetector(
        onTap: () {}, // swallow taps so the card doesn't dismiss the popup
        child: ProgressCard(
          title: _downloads.title,
          pct: _downloads.pct,
          eta: _downloads.eta,
          onCancel: _downloads.cancel,
          onHide: _hide,
        ),
      );
    }

    if (_message != null) {
      return GestureDetector(
        onTap: () {},
        child: NbCard(
          tag: 'Heads up',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_message!,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: NbText.body(c.ink, size: 15)),
              const SizedBox(height: 12),
              NbButton(
                label: 'Close',
                compact: true,
                variant: NbVariant.secondary,
                onPressed: () => YtDlp.closeSelf(),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
