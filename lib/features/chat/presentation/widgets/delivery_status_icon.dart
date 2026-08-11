import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// The one-tick / two-tick / blue-tick delivery indicator.
///
/// Shared by the conversation row and the message bubble; it previously existed
/// as two separate private widgets keyed off two separate enums that happened to
/// share a name, so the two screens could disagree about the same message.
class DeliveryStatusIcon extends StatelessWidget {
  const DeliveryStatusIcon({required this.status, super.key, this.size});

  final MessageDeliveryStatus status;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final chatColors = context.chatColors;
    final l10n = context.l10n;

    final (icon, color, label) = switch (status) {
      MessageDeliveryStatus.sent => (
          Icons.done_rounded,
          chatColors.bubbleMeta,
          l10n.messageStatusSent,
        ),
      MessageDeliveryStatus.delivered => (
          Icons.done_all_rounded,
          chatColors.bubbleMeta,
          l10n.messageStatusDelivered,
        ),
      MessageDeliveryStatus.read => (
          Icons.done_all_rounded,
          chatColors.readReceipt,
          l10n.messageStatusRead,
        ),
    };

    // Colour alone distinguishes delivered from read, so the state is also
    // exposed as text for screen readers and for anyone who cannot separate
    // grey from blue.
    return Semantics(
      label: label,
      child: Icon(icon, size: size ?? AppSizes.iconSmall, color: color),
    );
  }
}
