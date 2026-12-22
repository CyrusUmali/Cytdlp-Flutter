import 'package:flutter/material.dart';

/// Design tokens for the neo-brutalist "paper" look.
@immutable
class NbColors extends ThemeExtension<NbColors> {
  const NbColors({
    required this.bg,
    required this.bgWarm,
    required this.grid,
    required this.surface,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.accentDeep,
    required this.accentShadow,
    required this.green,
    required this.greenShadow,
    required this.greenTint,
    required this.peachTint,
    required this.highlight,
    required this.hardShadow,
  });

  final Color bg;
  final Color bgWarm;
  final Color grid;
  final Color surface;
  final Color ink;
  final Color inkSoft;
  final Color accent;
  final Color accentDeep;
  final Color accentShadow;
  final Color green;
  final Color greenShadow;
  final Color greenTint;
  final Color peachTint;
  final Color highlight;
  final Color hardShadow;

  Color get onAccent => Colors.white;
  Color get onGreen => Colors.white;
  Color get onHighlight => const Color(0xFF1A1A1A);

  static const light = NbColors(
    bg: Color(0xFFFBF6E6),
    bgWarm: Color(0xFFF7EBBD),
    grid: Color(0x0F000000),
    surface: Color(0xFFFFFCF4),
    ink: Color(0xFF1A1A1A),
    inkSoft: Color(0xFF5C5547),
    accent: Color(0xFFE8590C),
    accentDeep: Color(0xFFB8480F),
    accentShadow: Color(0xFFF4B98A),
    green: Color(0xFF2C5B4B),
    greenShadow: Color(0xFF8FB3A5),
    greenTint: Color(0xFFE3EFE9),
    peachTint: Color(0xFFFDEBDF),
    highlight: Color(0xFFF6B800),
    hardShadow: Color(0xFF1A1A1A),
  );

  static const dark = NbColors(
    bg: Color(0xFF14110B),
    bgWarm: Color(0xFF221C0F),
    grid: Color(0x0FFFFFFF),
    surface: Color(0xFF1F1B12),
    ink: Color(0xFFF1E9D6),
    inkSoft: Color(0xFFB4AA94),
    accent: Color(0xFFF06A1C),
    accentDeep: Color(0xFFF59A5B),
    accentShadow: Color(0xFF6A3412),
    green: Color(0xFF3E7A65),
    greenShadow: Color(0xFF1F3A30),
    greenTint: Color(0xFF18261F),
    peachTint: Color(0xFF2A1C12),
    highlight: Color(0xFFF6B800),
    hardShadow: Color(0xFF000000),
  );

  @override
  NbColors copyWith() => this;

  @override
  NbColors lerp(ThemeExtension<NbColors>? other, double t) {
    if (other is! NbColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension NbContext on BuildContext {
  NbColors get nb => Theme.of(this).extension<NbColors>()!;
}
