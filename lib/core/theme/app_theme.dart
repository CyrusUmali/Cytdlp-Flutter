import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'nb_text.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final c = b == Brightness.light ? NbColors.light : NbColors.dark;
    final base = ThemeData(brightness: b, useMaterial3: true);
    final text = base.textTheme
        .apply(fontFamily: 'Outfit', bodyColor: c.ink, displayColor: c.ink);

    OutlinedBorder squareBorder() => RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: c.ink, width: 2),
        );

    return base.copyWith(
      // The grid background paints behind everything, so scaffolds stay clear.
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: c.surface,
      colorScheme: ColorScheme.fromSeed(seedColor: c.accent, brightness: b).copyWith(
        primary: c.accent,
        onPrimary: Colors.white,
        surface: c.surface,
        onSurface: c.ink,
      ),
      textTheme: text,
      extensions: [c],
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionHandleColor: c.accent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        elevation: 0,
        shape: squareBorder(),
        textStyle: NbText.mono(c.ink, size: 12, weight: FontWeight.w500, spacing: 0.4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        actionTextColor: c.accent,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        contentTextStyle: NbText.mono(c.bg, size: 12, weight: FontWeight.w500, spacing: 0.3),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: Border(
          top: BorderSide(color: c.ink, width: 2),
          left: BorderSide(color: c.ink, width: 2),
          right: BorderSide(color: c.ink, width: 2),
        ),
      ),
    );
  }
}
