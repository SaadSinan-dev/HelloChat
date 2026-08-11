import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/widgets/app_avatar.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';

/// App bar for a conversation thread.
///
/// [conversation] is null until the header loads, in which case the bar renders
/// its own placeholder rather than the screen deferring the whole scaffold.
class ThreadAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ThreadAppBar({required this.conversation, super.key});

  final Conversation? conversation;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final conversation = this.conversation;
    final l10n = context.l10n;

    return AppBar(
      titleSpacing: 0,
      title: conversation == null
          ? const SizedBox.shrink()
          : Row(
              children: [
                AppAvatar(
                  name: conversation.title,
                  imageUrl: conversation.avatarUrl,
                  isGroup: conversation.isGroup,
                  radius: AppSizes.avatarRadiusSmall,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        conversation.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Presence is only claimed for people, and only when
                      // known — a group never reports "online".
                      if (conversation.showsPresence)
                        Text(
                          l10n.presenceOnline,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.chatColors.presenceOnline,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
