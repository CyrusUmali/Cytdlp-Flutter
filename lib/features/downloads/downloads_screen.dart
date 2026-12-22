import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/history_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/nb_text.dart';
import '../../core/utils/log.dart';
import '../../core/utils/snack.dart';
import '../../data/models/history_item.dart';
import '../../data/ytdlp_service.dart';
import '../../widgets/nb_button.dart';
import '../../widgets/nb_card.dart';
import '../../widgets/nb_dialog.dart';
import 'history_tile.dart';

/// Everything you've downloaded, newest first.
class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key, required this.history, required this.onGoHome});

  final HistoryController history;
  final VoidCallback onGoHome;

  Future<void> _open(BuildContext context, HistoryItem h) async {
    try {
      await YtDlp.open(h.uri, audio: h.isAudio);
    } on PlatformException catch (e) {
      logError('open', e);
      if (context.mounted) showSnack(context, e.message ?? 'Could not open file');
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Clear list?',
      message: 'This only clears the list. Your files stay in Downloads/Cytdlp.',
      confirmLabel: 'Clear',
    );
    if (ok) await history.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nb;

    return ListenableBuilder(
      listenable: history,
      builder: (context, _) {
        final items = history.items;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
          children: [
            NbCard(
              tag: 'Library',
              tone: NbTone.green,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Downloads', style: NbText.display(c.ink, size: 30)),
                        const SizedBox(height: 6),
                        Text(
                          '${items.length} ${items.length == 1 ? 'FILE' : 'FILES'} · DOWNLOADS/CYTDLP',
                          style: NbText.mono(c.green, size: 10.5),
                        ),
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    NbButton(
                      label: 'Clear',
                      icon: Icons.delete_sweep_outlined,
                      compact: true,
                      variant: NbVariant.secondary,
                      onPressed: () => _confirmClear(context),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (items.isEmpty)
              _EmptyState(onGoHome: onGoHome)
            else
              for (final h in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HistoryTile(
                    item: h,
                    onOpen: () => _open(context, h),
                    onRemove: () => history.remove(h),
                    onDelete: () => history.remove(h, deleteFile: true),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onGoHome});
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    return NbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('NOTHING HERE YET', style: NbText.mono(c.accentDeep, size: 10.5)),
          const SizedBox(height: 8),
          Text('Your finished downloads will show up in this list.',
              style: NbText.body(c.inkSoft, size: 15)),
          const SizedBox(height: 16),
          NbButton(label: 'Go grab something', icon: Icons.download_rounded, onPressed: onGoHome),
        ],
      ),
    );
  }
}
