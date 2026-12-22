import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/nb_text.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/history_item.dart';
import '../../widgets/dashed_decor.dart';
import '../../widgets/nb_button.dart';
import '../../widgets/nb_icon_box.dart';

/// One finished download: peach for video, mint for audio, dashed outline.
class HistoryTile extends StatelessWidget {
  const HistoryTile({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onRemove,
    required this.onDelete,
  });

  final HistoryItem item;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final audio = item.isAudio;
    final meta = [
      audio ? 'MP3' : 'MP4',
      formatBytes(item.size),
      if (item.channel != null) item.channel!,
    ].join(' · ').toUpperCase();

    return DashedBox(
      color: audio ? c.greenTint : c.peachTint,
      borderColor: audio ? c.green : c.accent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumb(item: item),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: NbText.title(c.ink, size: 15)),
                const SizedBox(height: 4),
                Text(meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NbText.mono(audio ? c.green : c.accentDeep, size: 10)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    NbButton(
                      label: 'Open',
                      icon: Icons.play_arrow_rounded,
                      compact: true,
                      onPressed: onOpen,
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      tooltip: 'More',
                      onSelected: (v) => v == 'delete' ? onDelete() : onRemove(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'remove', child: Text('Remove from list')),
                        PopupMenuItem(value: 'delete', child: Text('Delete file')),
                      ],
                      child: const NbIconBox(icon: Icons.more_horiz_rounded, size: 34),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.item});
  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final fallback = Center(
      child: Icon(item.isAudio ? Icons.music_note_rounded : Icons.movie_outlined,
          color: c.ink, size: 28),
    );
    return SizedBox(
      width: 96,
      height: 72,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.ink, width: 2),
            ),
            child: item.thumbnail == null
                ? fallback
                : Image.network(item.thumbnail!,
                    fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: c.green,
              child: Text(item.isAudio ? 'MP3' : 'MP4',
                  style: NbText.mono(c.onGreen, size: 9.5, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
