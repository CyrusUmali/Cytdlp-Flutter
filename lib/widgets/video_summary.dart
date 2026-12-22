import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';
import '../data/models/video_info.dart';

/// Thumbnail + title + channel/duration line.
class VideoSummary extends StatelessWidget {
  const VideoSummary({super.key, required this.info, this.compact = false});
  final VideoInfo info;

  /// Side-by-side layout (used in the popup); otherwise stacked.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final meta = [info.channel, info.durationText]
        .whereType<String>()
        .join(' · ')
        .toUpperCase();

    final thumb = info.thumbnail == null
        ? null
        : Container(
            decoration: BoxDecoration(border: Border.all(color: c.ink, width: 2)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                info.thumbnail!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => ColoredBox(color: c.peachTint),
              ),
            ),
          );

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          info.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: NbText.title(c.ink, size: compact ? 15 : 18),
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(meta, style: NbText.mono(c.accentDeep, size: 10.5)),
        ],
      ],
    );

    if (compact) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (thumb != null) ...[SizedBox(width: 128, child: thumb), const SizedBox(width: 12)],
          Expanded(child: texts),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (thumb != null) ...[thumb, const SizedBox(height: 12)],
        texts,
      ],
    );
  }
}
