import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/presentation/thread/thread_items.dart';
import 'package:hello_chat/features/chat/presentation/widgets/delivery_status_icon.dart';

/// A single message bubble.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.item,
    required this.formatter,
    required this.isGroup,
    required this.onLongPress,
    super.key,
  });

  final ThreadMessageItem item;
  final TimestampFormatter formatter;
  final bool isGroup;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final message = item.message;
    final chatColors = context.chatColors;
    final l10n = context.l10n;
    final isOutgoing = message.isOutgoing;

    final background =
        isOutgoing ? chatColors.outgoingBubble : chatColors.incomingBubble;
    final foreground =
        isOutgoing ? chatColors.onOutgoingBubble : chatColors.onIncomingBubble;

    return Semantics(
      label: isOutgoing
          ? l10n.semanticsSentByMe(
              message.isDeleted ? l10n.messageDeleted : message.body,
            )
          : l10n.semanticsReceivedMessage(
              message.senderName ?? '',
              message.isDeleted ? l10n.messageDeleted : message.body,
            ),
      onLongPress: onLongPress,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            // Directional insets keep the gutter on the correct side when the
            // app is in Arabic, and cap the bubble width without a LayoutBuilder.
            start: isOutgoing ? AppSpacing.huge : AppSpacing.sm,
            end: isOutgoing ? AppSpacing.sm : AppSpacing.huge,
            bottom: item.isLastInGroup ? AppSpacing.sm : AppSpacing.xxs,
          ),
          child: Align(
            alignment: isOutgoing
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: GestureDetector(
              onLongPress: message.isDeleted ? null : onLongPress,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: _radius(isOutgoing: isOutgoing),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md - 2,
                    vertical: AppSpacing.sm - 1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Sender is shown once per run of consecutive messages,
                      // and only where alignment does not already imply it.
                      if (isGroup &&
                          !isOutgoing &&
                          item.isFirstInGroup &&
                          message.senderName != null)
                        _SenderName(name: message.senderName!),
                      if (message.isQuoting && !message.isDeleted)
                        _QuotedPreview(text: message.quotedPreview ?? ''),
                      if (message.isDeleted)
                        _Tombstone(color: chatColors.bubbleMeta)
                      else
                        _Body(
                          text: message.body,
                          color: foreground,
                        ),
                      const SizedBox(height: AppSpacing.xxs),
                      _Meta(
                        time: formatter.time(message.sentAt),
                        status: message.isDeleted || !isOutgoing
                            ? null
                            : message.status,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Only the final bubble in a run gets the pointed corner, so a burst of
  /// messages reads as one block rather than as separate speech acts.
  BorderRadiusDirectional _radius({required bool isOutgoing}) {
    const round = Radius.circular(AppRadius.lg);
    const tail = Radius.circular(AppRadius.sm / 2);
    final pointed = item.isLastInGroup ? tail : round;

    return BorderRadiusDirectional.only(
      topStart: round,
      topEnd: round,
      bottomStart: isOutgoing ? round : pointed,
      bottomEnd: isOutgoing ? pointed : round,
    );
  }
}

class _SenderName extends StatelessWidget {
  const _SenderName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Text(
        name,
        style: context.textTheme.labelMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuotedPreview extends StatelessWidget {
  const _QuotedPreview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.colors.onSurface.withValues(alpha: 0.07),
        borderRadius: AppRadius.smAll,
        border: BorderDirectional(
          start: BorderSide(color: context.colors.primary, width: 3),
        ),
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.chatColors.bubbleMeta,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.bodyLarge?.copyWith(color: color),
    );
  }
}

class _Tombstone extends StatelessWidget {
  const _Tombstone({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.block_rounded, size: AppSizes.iconSmall, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(
          context.l10n.messageDeleted,
          style: context.textTheme.bodyMedium?.copyWith(
            color: color,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.time, this.status});

  final String time;

  /// Null for incoming and for deleted messages, where a delivery state has no
  /// meaning.
  final MessageDeliveryStatus? status;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          time,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.chatColors.bubbleMeta,
          ),
        ),
        if (status != null) ...[
          const SizedBox(width: AppSpacing.xs),
          DeliveryStatusIcon(status: status!),
        ],
      ],
    );
  }
}
