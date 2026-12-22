import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Tinted box with a dashed outline (the portfolio's project cards).
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    required this.color,
    required this.borderColor,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedRectPainter(borderColor),
      child: Container(color: color, padding: padding, child: child),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dash = 6.0;
    const gap = 4.0;
    final path = Path()..addRect(Offset.zero & size);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + dash, metric.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) => old.color != color;
}

/// Vertical dashed line with an arrow, linking one card to the next.
class DashedConnector extends StatelessWidget {
  const DashedConnector({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: CustomPaint(painter: _ConnectorPainter(context.nb.green)),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final arrowTop = size.height - 9;
    for (double y = 0; y < arrowTop; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 4, arrowTop)), line);
    }
    final arrow = Path()
      ..moveTo(x - 5, arrowTop)
      ..lineTo(x + 5, arrowTop)
      ..lineTo(x, size.height)
      ..close();
    canvas.drawPath(arrow, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) => old.color != color;
}
