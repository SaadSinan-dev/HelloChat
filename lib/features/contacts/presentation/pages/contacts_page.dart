import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/core/routing/app_routes.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/adaptive_content.dart';
import 'package:hello_chat/core/widgets/app_search_field.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';
import 'package:hello_chat/features/contacts/presentation/contact_sections.dart';
import 'package:hello_chat/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:hello_chat/features/contacts/presentation/cubit/contacts_state.dart';
import 'package:hello_chat/features/contacts/presentation/widgets/contact_tile.dart';

/// The contacts tab. Tapping a contact opens — and on first use creates — the
/// conversation with them.
class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveContent(
      child: Column(
        children: [
          AppSearchField(
            controller: _searchController,
            hintText: context.l10n.contactsSearchHint,
            onChanged: context.read<ContactsCubit>().search,
          ),
          Expanded(
            child: BlocBuilder<ContactsCubit, ContactsState>(
              builder: _buildBody,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ContactsState state) {
    if (state.isBusy && state.source.isEmpty) return const ListSkeleton();

    if (state.hasFailed && state.source.isEmpty) {
      return ErrorStateView(
        failure: state.failure!,
        onRetry: () => unawaited(context.read<ContactsCubit>().load()),
      );
    }

    if (state.isEmpty) {
      final l10n = context.l10n;
      return EmptyStateView(
        icon: state.isSearching
            ? Icons.person_search_rounded
            : Icons.contacts_outlined,
        title: state.isSearching
            ? l10n.contactsNoResultsTitle
            : l10n.contactsEmptyTitle,
        message: state.isSearching
            ? l10n.conversationsNoResultsBody(state.searchTerm)
            : l10n.contactsEmptyBody,
      );
    }

    return _ContactList(contacts: state.visible, onOpen: _openConversation);
  }

  /// Creates or reuses the thread, then navigates. Ordering matters: the route
  /// needs an id that exists, so navigation waits for the write to succeed.
  Future<void> _openConversation(Contact contact) async {
    final result = await context.read<ContactsCubit>().openConversationWith(
          contact,
        );
    if (!mounted) return;

    switch (result) {
      case Success(:final value):
        unawaited(context.push(AppRoutes.thread(value.id)));
      case Failed(:final failure):
        context.showFailure(failure);
    }
  }
}

class _ContactList extends StatelessWidget {
  const _ContactList({required this.contacts, required this.onOpen});

  final List<Contact> contacts;
  final ValueChanged<Contact> onOpen;

  @override
  Widget build(BuildContext context) {
    // Sections are derived once per build of the list, not per row, and the
    // input is already sorted so this is a single pass.
    final items = buildContactSections(contacts);
    final formatter = TimestampFormatter(
      l10n: context.l10n,
      localeName: Localizations.localeOf(context).toLanguageTag(),
    );

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return switch (item) {
          ContactSectionHeader(:final letter) => _SectionHeader(letter: letter),
          ContactEntry(:final contact) => ContactTile(
              key: ValueKey(contact.id),
              contact: contact,
              formatter: formatter,
              onTap: () => onOpen(contact),
            ),
        };
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        letter,
        style: context.textTheme.labelMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
