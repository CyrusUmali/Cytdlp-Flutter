import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/nb_text.dart';
import '../../core/utils/log.dart';
import '../../data/models/video_info.dart';
import '../../data/ytdlp_service.dart';
import '../../widgets/download_options.dart';
import '../../widgets/nb_button.dart';
import '../../widgets/video_summary.dart';

/// Bottom sheet that loads a link's info and returns a DownloadChoice.
class OptionsSheet extends StatefulWidget {
  const OptionsSheet({super.key, required this.url});
  final String url;

  @override
  State<OptionsSheet> createState() => _OptionsSheetState();
}

class _OptionsSheetState extends State<OptionsSheet> {
  VideoInfo? _info;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final info = await YtDlp.info(widget.url);
      if (mounted) setState(() => _info = info);
    } on PlatformException catch (e) {
      logError('sheet fetch', e);
      if (mounted) setState(() => _error = e.message ?? 'Could not fetch info');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final info = _info;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOUTUBE LINK DETECTED', style: NbText.mono(c.accentDeep, size: 10.5)),
            const SizedBox(height: 14),
            if (info != null) ...[
              VideoSummary(info: info, compact: true),
              const SizedBox(height: 18),
              DownloadOptions(
                key: ValueKey(info.url),
                info: info,
                onDownload: (choice) => Navigator.pop(context, choice),
              ),
            ] else if (_error != null) ...[
              Text('Could not load this video',
                  style: NbText.title(c.ink, size: 17)),
              const SizedBox(height: 8),
              Text(_error!,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: NbText.body(c.inkSoft, size: 13)),
              const SizedBox(height: 14),
              Row(
                children: [
                  NbButton(
                    label: 'Retry',
                    compact: true,
                    onPressed: () {
                      setState(() => _error = null);
                      _load();
                    },
                  ),
                  const SizedBox(width: 8),
                  NbButton(
                    label: 'Close',
                    compact: true,
                    variant: NbVariant.secondary,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent),
                    ),
                    const SizedBox(width: 12),
                    Text('FETCHING INFO…', style: NbText.mono(c.inkSoft, size: 11)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
