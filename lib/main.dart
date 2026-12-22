import 'package:flutter/material.dart';

import 'app.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final theme = await ThemeController.load();
  runApp(CytdlpApp(theme: theme));
}

/// Entry point used by PopupActivity (translucent window over other apps).
/// Must stay in this file and keep the pragma, or Android can't find it.
@pragma('vm:entry-point')
void popupMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PopupApp());
}
