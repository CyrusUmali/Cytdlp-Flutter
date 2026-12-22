import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';

/// Two tabs styled like the portfolio nav: the active one is highlighted yellow.
class NbBottomNav extends StatelessWidget {
  const NbBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    this.downloading = false,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final bool downloading;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;

    Widget tab(int i, IconData icon, String label, {bool dot = false}) {
      final selected = i == index;
      final fg = selected ? c.onHighlight : c.ink;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(i),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? c.highlight : c.surface,
              border: Border.all(color: c.ink, width: 2),
              boxShadow: selected
                  ? [BoxShadow(color: c.hardShadow, offset: const Offset(3, 3))]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
                Text(label, style: NbText.mono(fg, size: 12, weight: FontWeight.w700)),
                if (dot) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.ink, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 19, 12),
          child: Row(
            children: [
              tab(0, Icons.download_rounded, 'GRAB'),
              const SizedBox(width: 14),
              tab(1, Icons.folder_open_rounded, 'DOWNLOADS', dot: downloading),
            ],
          ),
        ),
      ),
    );
  }
}
