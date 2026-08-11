import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/app_avatar.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';

class ContactTile extends StatelessWidget {
  const ContactTile({
    required this.contact,
    required this.formatter,
    required this.onTap,
    super.key,
  });

  final Contact contact;
  final TimestampFormatter formatter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Announced as one action — "Message Layla Kareem" — rather than as a
    // name, a status line and an unlabelled icon.
    return Semantics(
      button: true,
      label: l10n.messageContact(contact.name),
      onTap: onTap,
      child: ExcludeSemantics(
        child: _tile(context),
      ),
    );
  }

  Widget _tile(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: AppAvatar(
        name: contact.name,
        imageUrl: contact.avatarUrl,
        showPresence: contact.isOnline,
      ),
      title: Text(
        contact.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        _presenceLabel(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodySmall?.copyWith(
          color: contact.isOnline
              ? context.chatColors.presenceOnline
              : context.colors.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.chat_bubble_outline_rounded,
        size: AppSizes.iconMedium,
        color: context.colors.primary,
      ),
    );
  }

  String _presenceLabel(BuildContext context) {
    if (contact.isOnline) return context.l10n.presenceOnline;

    final lastSeen = contact.lastSeenAt;
    if (lastSeen == null) return contact.phoneNumber;
    return formatter.conversationTimestamp(lastSeen);
  }
}
