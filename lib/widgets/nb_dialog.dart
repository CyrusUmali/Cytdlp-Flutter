import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/nb_text.dart';
import 'nb_button.dart';

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final c = context.nb;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: c.ink, width: 2),
      ),
      title: Text(title, style: NbText.title(c.ink, size: 20)),
      content: Text(message, style: NbText.body(c.inkSoft)),
      actions: [
        NbButton(
          label: 'Cancel',
          variant: NbVariant.secondary,
          compact: true,
          onPressed: () => Navigator.pop(ctx, false),
        ),
        NbButton(
          label: confirmLabel,
          compact: true,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
  return result ?? false;
}
