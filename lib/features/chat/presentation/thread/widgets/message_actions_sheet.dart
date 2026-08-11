import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

enum MessageAction { reply, copy, delete }

/// Long-press menu for a message. Returns the chosen action, or null if
/// dismissed.
Future<MessageAction?> showMessageActions(
  BuildContext context,
  Message message,
) {
  return showModalBottomSheet<MessageAction>(
    context: context,
    builder: (_) => _MessageActionsSheet(message: message),
  );
}

class _MessageActionsSheet extends StatelessWidget {
  const _MessageActionsSheet({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destructive = context.chatColors.destructiveAction;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.reply_rounded),
            title: Text(l10n.actionReply),
            onTap: () => Navigator.pop(context, MessageAction.reply),
          ),
          ListTile(
            leading: const Icon(Icons.content_copy_rounded),
            title: Text(l10n.actionCopy),
            onTap: () => Navigator.pop(context, MessageAction.copy),
          ),
          // Deleting someone else's message is not something this app can do,
          // so the option is not offered rather than shown and then refused.
          if (message.isOutgoing)
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: destructive),
              title: Text(
                l10n.actionDelete,
                style: TextStyle(color: destructive),
              ),
              onTap: () => Navigator.pop(context, MessageAction.delete),
            ),
        ],
      ),
    );
  }
}
