import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';
import '../data/models/download_choice.dart';
import '../data/models/video_info.dart';
import 'nb_button.dart';
import 'nb_chip.dart';

/// Video/Audio toggle, quality chips and the Download button.
/// Shared by the Home screen and the popup sheet.
class DownloadOptions extends StatefulWidget {
  const DownloadOptions({
    super.key,
    required this.info,
    required this.onDownload,
    this.enabled = true,
  });

  final VideoInfo info;
  final ValueChanged<DownloadChoice> onDownload;
  final bool enabled;

  @override
  State<DownloadOptions> createState() => _DownloadOptionsState();
}

class _DownloadOptionsState extends State<DownloadOptions> {
  bool _audio = false;
  int? _height;
  int? _abr;

  @override
  void initState() {
    super.initState();
    _height = widget.info.heights.isNotEmpty ? widget.info.heights.first : null;
    _abr = widget.info.abrs.isNotEmpty ? widget.info.abrs.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final options = _audio ? widget.info.abrs : widget.info.heights;
    final selected = _audio ? _abr : _height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: NbButton(
                label: 'Video',
                icon: Icons.videocam_outlined,
                variant: _audio ? NbVariant.secondary : NbVariant.highlight,
                onPressed: () => setState(() => _audio = false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NbButton(
                label: 'Audio',
                icon: Icons.music_note_outlined,
                variant: _audio ? NbVariant.highlight : NbVariant.secondary,
                onPressed: () => setState(() => _audio = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _audio ? 'MAX BITRATE' : 'MAX RESOLUTION',
          style: NbText.mono(c.accentDeep, size: 10.5),
        ),
        const SizedBox(height: 8),
        if (options.isEmpty)
          Text('Best available quality will be used.',
              style: NbText.body(c.inkSoft))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                NbChip(
                  label: _audio ? '$o kbps' : '${o}p',
                  selected: selected == o,
                  onTap: () => setState(() {
                    if (_audio) {
                      _abr = o;
                    } else {
                      _height = o;
                    }
                  }),
                ),
            ],
          ),
        const SizedBox(height: 20),
        NbButton(
          label: widget.enabled
              ? (_audio ? 'Download MP3' : 'Download MP4')
              : 'Download running…',
          icon: Icons.download_rounded,
          expand: true,
          onPressed: widget.enabled
              ? () => widget.onDownload(
                    DownloadChoice(widget.info, _audio, _height, _abr),
                  )
              : null,
        ),
      ],
    );
  }
}
