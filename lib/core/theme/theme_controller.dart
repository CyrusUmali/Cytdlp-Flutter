import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds light / dark / system and remembers the choice.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController(super.value);

  static const _key = 'theme_mode';

  static Future<ThemeController> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final mode = switch (p.getString(_key)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
      return ThemeController(mode);
    } catch (_) {
      return ThemeController(ThemeMode.system);
    }
  }

  /// Flip based on what is currently on screen (so "system" works too).
  Future<void> toggle(Brightness current) async {
    value = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, value == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {}
  }
}
