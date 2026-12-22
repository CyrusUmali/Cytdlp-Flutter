import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';
import '../core/utils/formatters.dart';
import 'nb_button.dart';
import 'nb_card.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.title,
    required this.pct,
    required this.eta,
    required this.onCancel,
    this.onHide,
  });

  final String title;
  final double pct;
  final int eta;
  final VoidCallback onCancel;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final processing = pct >= 100;
    final label = processing
        ? 'PROCESSING…'
        : '${pct.toStringAsFixed(1)}%${eta > 0 ? '  ·  ETA ${formatEta(eta)}' : ''}';

    return NbCard(
      tag: 'Downloading',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: NbText.title(c.ink, size: 15)),
          const SizedBox(height: 12),
          Container(
            height: 18,
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.ink, width: 2),
            ),
            child: (pct <= 0 || processing)
                ? LinearProgressIndicator(
                    minHeight: 14,
                    color: c.accent,
                    backgroundColor: Colors.transparent,
                  )
                : Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: (pct / 100).clamp(0.0, 1.0),
                      heightFactor: 1,
                      child: ColoredBox(color: c.accent),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text(label, style: NbText.mono(c.ink, size: 11.5))),
              NbButton(
                label: 'Cancel',
                compact: true,
                variant: NbVariant.secondary,
                onPressed: onCancel,
              ),
              if (onHide != null) ...[
                const SizedBox(width: 8),
                NbButton(
                  label: 'Hide',
                  compact: true,
                  variant: NbVariant.secondary,
                  onPressed: onHide,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
