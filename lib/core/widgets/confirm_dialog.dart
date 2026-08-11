import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';

/// Asks the user to confirm an irreversible action.
///
/// Returns `false` — never null — when dismissed by tapping outside or pressing
/// back, so callers cannot accidentally treat "cancelled" as "confirmed".
Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool isDestructive = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final destructiveColor = dialogContext.chatColors.destructiveAction;

      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: isDestructive
                ? TextButton.styleFrom(foregroundColor: destructiveColor)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
