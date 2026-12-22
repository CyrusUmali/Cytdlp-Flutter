import 'package:flutter/material.dart';

/// Text styles. Fonts are bundled in assets/fonts (see pubspec.yaml),
/// so nothing is downloaded at runtime and it works offline.
/// Outfit for words, JetBrains Mono for small uppercase labels.
class NbText {
  NbText._();

  static const _sans = 'Outfit';
  static const _mono = 'JetBrainsMono';

  static TextStyle mono(
    Color color, {
    double size = 11,
    FontWeight weight = FontWeight.w600,
    double spacing = 1.2,
  }) =>
      TextStyle(
        fontFamily: _mono,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        color: color,
      );

  static TextStyle display(Color color, {double size = 32}) => TextStyle(
        fontFamily: _sans,
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.05,
        color: color,
      );

  static TextStyle title(Color color, {double size = 17}) => TextStyle(
        fontFamily: _sans,
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: color,
      );

  static TextStyle body(Color color, {double size = 14}) => TextStyle(
        fontFamily: _sans,
        fontSize: size,
        height: 1.35,
        color: color,
      );
}
