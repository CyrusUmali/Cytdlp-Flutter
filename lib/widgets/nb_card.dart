import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';

enum NbTone { orange, green }

/// The little label that sits on a card's top-left border (FRONTEND, GATEWAY…).
class NbTag extends StatelessWidget {
  const NbTag({super.key, required this.label, this.tone = NbTone.orange});
  final String label;
  final NbTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone == NbTone.orange ? c.accent : c.green,
        border: Border.all(color: c.ink, width: 2),
      ),
      child: Text(
        label.toUpperCase(),
        style: NbText.mono(Colors.white, size: 11, weight: FontWeight.w700),
      ),
    );
  }
}

/// Flat card: thick ink border + hard offset shadow, optional corner tag.
class NbCard extends StatelessWidget {
  const NbCard({
    super.key,
    required this.child,
    this.tag,
    this.tone = NbTone.orange,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final String? tag;
  final NbTone tone;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final hasTag = tag != null;
    final shadow = tone == NbTone.orange ? c.accentShadow : c.greenShadow;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(top: hasTag ? 12 : 0, right: 6, bottom: 6),
          child: Container(
            width: double.infinity,
            padding: padding.copyWith(top: padding.top + (hasTag ? 10 : 0)),
            decoration: BoxDecoration(
              color: color ?? c.surface,
              border: Border.all(color: c.ink, width: 2),
              boxShadow: [BoxShadow(color: shadow, offset: const Offset(6, 6))],
            ),
            child: child,
          ),
        ),
        if (hasTag) Positioned(left: 14, top: 0, child: NbTag(label: tag!, tone: tone)),
      ],
    );
  }
}
