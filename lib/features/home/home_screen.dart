import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/download_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/nb_text.dart';
import '../../core/utils/log.dart';
import '../../core/utils/snack.dart';
import '../../data/models/video_info.dart';
import '../../data/ytdlp_service.dart';
import '../../widgets/dashed_decor.dart';
import '../../widgets/download_options.dart';
import '../../widgets/nb_button.dart';
import '../../widgets/nb_card.dart';
import '../../widgets/nb_input.dart';
import '../../widgets/progress_card.dart';
import '../../widgets/video_summary.dart';

/// Paste a link, fetch info, pick a quality, download.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.downloads, required this.sharedUrl});

  final DownloadController downloads;

  /// Set by the shell when a link arrives through Share -> Cytdlp.
  final ValueNotifier<String?> sharedUrl;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _url = TextEditingController();
  VideoInfo? _info;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    widget.sharedUrl.addListener(_onShared);
  }

  @override
  void dispose() {
    widget.sharedUrl.removeListener(_onShared);
    _url.dispose();
    super.dispose();
  }

  void _onShared() {
    final u = widget.sharedUrl.value;
    if (u == null) return;
    _url.text = u;
    _fetch();
  }

  Future<void> _paste() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    final t = d?.text?.trim();
    if (t != null && t.isNotEmpty) _url.text = t;
  }

  Future<void> _fetch() async {
    final url = _url.text.trim();
    if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(url)) {
      showSnack(context, 'Enter a valid URL starting with http:// or https://');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _fetching = true;
      _info = null;
    });
    try {
      final info = await YtDlp.info(url);
      if (mounted) setState(() => _info = info);
    } on PlatformException catch (e) {
      logError('fetch', e);
      if (mounted) showSnack(context, e.message ?? 'Could not fetch info');
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final info = _info;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
      children: [
        NbCard(
          tag: 'Grab',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ON-DEVICE · YT-DLP · FFMPEG',
                  style: NbText.mono(c.accentDeep, size: 10.5)),
              const SizedBox(height: 8),
              Text('Grab any video.', style: NbText.display(c.ink, size: 34)),
              const SizedBox(height: 6),
              Text('Paste a YouTube link, pick a quality, done.',
                  style: NbText.body(c.inkSoft, size: 15)),
              const SizedBox(height: 18),
              TextField(
                controller: _url,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _fetch(),
                style: NbText.mono(c.ink, size: 13, weight: FontWeight.w500, spacing: 0),
                decoration: nbInputDecoration(
                  context,
                  hint: 'https://youtube.com/watch?v=…',
                  suffix: IconButton(
                    onPressed: _paste,
                    tooltip: 'Paste',
                    icon: Icon(Icons.content_paste_rounded, color: c.ink),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              NbButton(
                label: _fetching ? 'Fetching…' : 'Fetch info',
                icon: Icons.search_rounded,
                expand: true,
                onPressed: _fetching ? null : _fetch,
              ),
            ],
          ),
        ),
        if (_fetching)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent),
                ),
                const SizedBox(width: 10),
                Text('READING VIDEO DETAILS…', style: NbText.mono(c.inkSoft, size: 11)),
              ],
            ),
          ),
        if (info != null) ...[
          const DashedConnector(),
          NbCard(
            tag: 'Video',
            tone: NbTone.green,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VideoSummary(info: info),
                const SizedBox(height: 18),
                ListenableBuilder(
                  listenable: widget.downloads,
                  builder: (context, _) => DownloadOptions(
                    key: ValueKey(info.url),
                    info: info,
                    enabled: !widget.downloads.isRunning,
                    onDownload: widget.downloads.start,
                  ),
                ),
              ],
            ),
          ),
        ],
        ListenableBuilder(
          listenable: widget.downloads,
          builder: (context, _) {
            final d = widget.downloads;
            if (!d.isRunning) return const SizedBox.shrink();
            return Column(
              children: [
                const DashedConnector(),
                ProgressCard(
                  title: d.title,
                  pct: d.pct,
                  eta: d.eta,
                  onCancel: d.cancel,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
