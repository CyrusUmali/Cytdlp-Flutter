import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';

enum NbVariant { primary, secondary, highlight }

/// Flat button with a hard shadow that "presses in" when tapped.
class NbButton extends StatefulWidget {
  const NbButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = NbVariant.primary,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final NbVariant variant;
  final bool expand;
  final bool compact;

  @override
  State<NbButton> createState() => _NbButtonState();
}

class _NbButtonState extends State<NbButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final enabled = widget.onPressed != null;

    final (bg, fg) = switch (widget.variant) {
      NbVariant.primary => (c.accent, c.onAccent),
      NbVariant.secondary => (c.surface, c.ink),
      NbVariant.highlight => (c.highlight, c.onHighlight),
    };

    final rest = widget.compact ? 3.0 : 4.0;
    final off = (_down && enabled) ? 1.0 : rest;
    final pad = widget.compact
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 7)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 13);

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: widget.compact ? 16 : 19, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NbText.title(fg, size: widget.compact ? 13 : 15),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTap: widget.onPressed,
        child: Padding(
          padding: EdgeInsets.only(right: rest, bottom: rest),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            transform: Matrix4.translationValues(rest - off, rest - off, 0),
            padding: pad,
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: c.ink, width: 2),
              boxShadow: [BoxShadow(color: c.hardShadow, offset: Offset(off, off))],
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
