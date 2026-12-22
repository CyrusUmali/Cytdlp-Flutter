import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/popup/popup_page.dart';
import 'features/shell/app_shell.dart';
import 'widgets/grid_background.dart';

/// The full app: grid-paper background, light/dark toggle, tabbed shell.
class CytdlpApp extends StatelessWidget {
  const CytdlpApp({super.key, required this.theme});
  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => MaterialApp(
        title: 'Cytdlp',
        debugShowCheckedModeBanner: false,
        themeMode: theme.value,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        builder: (context, child) => GridBackground(child: child ?? const SizedBox()),
        home: AppShell(theme: theme),
      ),
    );
  }
}

/// The popup window: no grid background, so the app underneath shows through.
class PopupApp extends StatelessWidget {
  const PopupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const PopupPage(),
    );
  }
}
