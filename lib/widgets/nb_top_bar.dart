import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';
import '../core/theme/theme_controller.dart';
import 'nb_icon_box.dart';

/// Logo on the left; theme bulb and menu on the right; ink line underneath.
class NbTopBar extends StatelessWidget {
  const NbTopBar({super.key, required this.theme, required this.onMenu});

  final ThemeController theme;
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final c = context.nb;
    final brightness = Theme.of(context).brightness;

    PopupMenuItem<String> item(String value, IconData icon, String label) =>
        PopupMenuItem<String>(
          value: value,
          child: Row(children: [
            Icon(icon, size: 18, color: c.ink),
            const SizedBox(width: 10),
            Text(label),
          ]),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(bottom: BorderSide(color: c.ink, width: 2)),
      ),
      child: Row(
        children: [
   
   


            Image.asset(
  'assets/icon/splash_logo.png',
  width: 38,
  height: 38,
  fit: BoxFit.contain,
  errorBuilder: (_, __, ___) =>
      Icon(Icons.arrow_downward_rounded, color: c.accent, size: 26),
),

          const SizedBox(width: 10),
          Text('Cytdlp', style: NbText.title(c.ink, size: 21)),
          const Spacer(),
          NbIconBox(
            icon: brightness == Brightness.dark
                ? Icons.lightbulb_rounded
                : Icons.lightbulb_outline_rounded,
            onTap: () => theme.toggle(brightness),
          ),
          const SizedBox(width: 10),
          PopupMenuButton<String>(
            onSelected: onMenu,
            tooltip: 'Menu',
            offset: const Offset(0, 46),
            padding: EdgeInsets.zero,
            itemBuilder: (_) => [
              item('update', Icons.system_update_alt_rounded, 'Update yt-dlp'),
              item('bubble', Icons.bubble_chart_outlined, 'Start floating bubble'),
              item('bubble_off', Icons.close_rounded, 'Stop floating bubble'),
            ],
            child: const NbIconBox(icon: Icons.more_horiz_rounded),
          ),
        ],
      ),
    );
  }
}
