import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';

/// Selectable tag, styled like the portfolio's skill chips.
class NbChip extends StatelessWidget {
  const NbChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.green : c.surface,
          border: Border.all(color: c.ink, width: 1.5),
        ),
        child: Text(
          label,
          style: NbText.mono(
            selected ? c.onGreen : c.ink,
            size: 12,
            weight: FontWeight.w600,
            spacing: 0.4,
          ),
        ),
      ),
    );
  }
}
