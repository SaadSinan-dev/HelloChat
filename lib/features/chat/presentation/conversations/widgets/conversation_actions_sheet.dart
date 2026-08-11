import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';

/// What the user chose from the long-press menu.
enum ConversationAction { togglePin, toggleMute, markAsRead, archive, delete }

/// Presents the per-conversation action menu and returns the choice.
///
/// The sheet only reports intent; the page performs it. That keeps the sheet a
/// pure function of its input and means the action can be unit tested without
/// standing up a cubit.
Future<ConversationAction?> showConversationActions(
  BuildContext context,
  Conversation conversation,
) {
  return showModalBottomSheet<ConversationAction>(
    context: context,
    builder: (_) => _ConversationActionsSheet(conversation: conversation),
  );
}

class _ConversationActionsSheet extends StatelessWidget {
  const _ConversationActionsSheet({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destructive = context.chatColors.destructiveAction;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.push_pin_outlined),
            title: Text(
              conversation.isPinned ? l10n.actionUnpin : l10n.actionPin,
            ),
            onTap: () =>
                Navigator.pop(context, ConversationAction.togglePin),
          ),
          ListTile(
            leading: Icon(
              conversation.isMuted
                  ? Icons.volume_up_outlined
                  : Icons.volume_off_outlined,
            ),
            title: Text(
              conversation.isMuted ? l10n.actionUnmute : l10n.actionMute,
            ),
            onTap: () =>
                Navigator.pop(context, ConversationAction.toggleMute),
          ),
          // Only offered when it would do something.
          if (conversation.hasUnread)
            ListTile(
              leading: const Icon(Icons.mark_chat_read_outlined),
              title: Text(l10n.actionMarkAsRead),
              onTap: () =>
                  Navigator.pop(context, ConversationAction.markAsRead),
            ),
          ListTile(
            leading: const Icon(Icons.archive_outlined),
            title: Text(l10n.actionArchive),
            onTap: () => Navigator.pop(context, ConversationAction.archive),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline_rounded, color: destructive),
            title: Text(
              l10n.actionDelete,
              style: TextStyle(color: destructive),
            ),
            onTap: () => Navigator.pop(context, ConversationAction.delete),
          ),
        ],
      ),
    );
  }
}
