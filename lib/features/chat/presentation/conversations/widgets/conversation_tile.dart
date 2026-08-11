import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/app_avatar.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/presentation/widgets/delivery_status_icon.dart';

/// One row in the conversation list.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    required this.conversation,
    required this.formatter,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final Conversation conversation;

  /// Built once by the list and shared by every row, rather than each row
  /// constructing its own `DateFormat`.
  final TimestampFormatter formatter;

  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final preview = _preview(context);

    return Semantics(
      button: true,
      // The row is announced as a single unit. Without this a screen reader
      // reads five disconnected fragments: name, time, tick, preview, badge.
      label: [
        l10n.semanticsConversationTile(conversation.title, preview),
        if (conversation.hasUnread)
          l10n.unreadMessagesCount(conversation.unreadCount),
        if (conversation.isMuted) l10n.conversationMuted,
        if (conversation.isPinned) l10n.conversationPinned,
      ].join('. '),
      // Actions are re-declared here because the children are excluded below;
      // without them the row would be readable but not activatable.
      onTap: onTap,
      onLongPress: onLongPress,
      child: ExcludeSemantics(
        child: Material(
          color: conversation.isPinned
              ? colors.surfaceContainerHighest.withValues(alpha: 0.4)
              : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  AppAvatar(
                    name: conversation.title,
                    imageUrl: conversation.avatarUrl,
                    isGroup: conversation.isGroup,
                    showPresence: conversation.showsPresence,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TitleRow(
                          conversation: conversation,
                          formatter: formatter,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _PreviewRow(
                          conversation: conversation,
                          preview: preview,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The preview text, which is also what the screen-reader label uses — so the
  /// two can never drift apart.
  String _preview(BuildContext context) {
    final last = conversation.lastMessage;
    if (last == null) return '';
    if (last.isDeleted) return context.l10n.messageDeleted;

    final sender = last.senderName;
    if (conversation.isGroup && !last.isOutgoing && sender != null) {
      return '$sender: ${last.body}';
    }
    return last.body;
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.conversation, required this.formatter});

  final Conversation conversation;
  final TimestampFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final highlight = conversation.hasUnread && !conversation.isMuted;

    return Row(
      children: [
        if (conversation.isMuted)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: Icon(
              Icons.volume_off_rounded,
              size: AppSizes.iconSmall,
              color: colors.onSurfaceVariant,
            ),
          ),
        Expanded(
          child: Text(
            conversation.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          formatter.conversationTimestamp(conversation.updatedAt),
          style: context.textTheme.labelSmall?.copyWith(
            color: highlight ? colors.primary : colors.onSurfaceVariant,
            fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.conversation, required this.preview});

  final Conversation conversation;
  final String preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final last = conversation.lastMessage;
    final showsTicks =
        last != null && last.isOutgoing && !last.isDeleted;

    return Row(
      children: [
        if (showsTicks) ...[
          DeliveryStatusIcon(status: last.status),
          const SizedBox(width: AppSpacing.xs),
        ],
        Expanded(
          child: Text(
            preview,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyMedium?.copyWith(
              color: conversation.hasUnread
                  ? colors.onSurface
                  : colors.onSurfaceVariant,
              fontWeight:
                  conversation.hasUnread ? FontWeight.w500 : FontWeight.w400,
              fontStyle: (last?.isDeleted ?? false)
                  ? FontStyle.italic
                  : FontStyle.normal,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        if (conversation.hasUnread)
          _UnreadBadge(
            count: conversation.unreadCount,
            isMuted: conversation.isMuted,
          )
        else if (conversation.isPinned)
          Icon(
            Icons.push_pin_rounded,
            size: AppSizes.iconSmall,
            color: colors.onSurfaceVariant,
          ),
      ],
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.isMuted});

  final int count;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // A muted chat still counts, but should not compete for attention.
    final background = isMuted ? colors.surfaceContainerHighest : colors.primary;
    final foreground = isMuted ? colors.onSurfaceVariant : colors.onPrimary;

    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: context.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
