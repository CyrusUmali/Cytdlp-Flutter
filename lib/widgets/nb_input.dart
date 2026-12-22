import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';

InputDecoration nbInputDecoration(
  BuildContext context, {
  String? hint,
  Widget? suffix,
}) {
  final c = context.nb;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: NbText.mono(c.inkSoft, size: 12, weight: FontWeight.w400, spacing: 0),
    filled: true,
    fillColor: c.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border(c.ink, 2),
    enabledBorder: border(c.ink, 2),
    focusedBorder: border(c.accent, 2.5),
    suffixIcon: suffix,
  );
}
