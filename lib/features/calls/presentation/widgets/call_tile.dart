import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/app_avatar.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';

class CallTile extends StatelessWidget {
  const CallTile({required this.entry, required this.formatter, super.key});

  final CallLogEntry entry;
  final TimestampFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destructive = context.chatColors.destructiveAction;

    final (icon, label) = switch (entry.direction) {
      CallDirection.incoming => (Icons.call_received_rounded, l10n.callIncoming),
      CallDirection.outgoing => (Icons.call_made_rounded, l10n.callOutgoing),
      CallDirection.missed => (Icons.call_missed_rounded, l10n.callMissed),
    };

    return ListTile(
      leading: AppAvatar(
        name: entry.contactName,
        radius: AppSizes.avatarRadiusSmall,
      ),
      title: Text(
        entry.contactName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          // Missed calls are tinted, but the word "Missed" below carries the
          // same information for anyone who cannot rely on colour.
          color: entry.isMissed ? destructive : null,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(
            icon,
            size: AppSizes.iconSmall,
            color: entry.isMissed
                ? destructive
                : context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              '$label · ${formatter.conversationTimestamp(entry.occurredAt)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      trailing: Icon(
        entry.medium == CallMedium.video
            ? Icons.videocam_outlined
            : Icons.call_outlined,
        color: context.colors.primary,
      ),
    );
  }
}
