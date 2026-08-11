import 'package:flutter/material.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';

/// All / Unread / Groups selector.
class ConversationFilterBar extends StatelessWidget {
  const ConversationFilterBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ConversationFilter selected;
  final ValueChanged<ConversationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final labels = {
      ConversationFilter.all: l10n.filterAll,
      ConversationFilter.unread: l10n.filterUnread,
      ConversationFilter.groups: l10n.filterGroups,
    };

    return SizedBox(
      height: 44,
      child: ListView(
        // Horizontal scrolling so the row degrades gracefully at large text
        // scales instead of overflowing.
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: [
          for (final entry in labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: FilterChip(
                label: Text(entry.value),
                selected: selected == entry.key,
                showCheckmark: false,
                onSelected: (_) => onSelected(entry.key),
              ),
            ),
        ],
      ),
    );
  }
}
