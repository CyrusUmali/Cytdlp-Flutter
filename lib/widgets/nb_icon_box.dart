import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Square outlined icon button (the portfolio's bulb toggle).
class NbIconBox extends StatelessWidget {
  const NbIconBox({super.key, required this.icon, this.onTap, this.size = 40});
  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.ink, width: 2),
        ),
        child: Icon(icon, size: size * 0.5, color: c.ink),
      ),
    );
  }
}
