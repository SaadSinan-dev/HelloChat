import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/core/routing/app_routes.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/adaptive_content.dart';
import 'package:hello_chat/core/widgets/app_search_field.dart';
import 'package:hello_chat/core/widgets/confirm_dialog.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_cubit.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_state.dart';
import 'package:hello_chat/features/chat/presentation/conversations/widgets/conversation_actions_sheet.dart';
import 'package:hello_chat/features/chat/presentation/conversations/widgets/conversation_filter_bar.dart';
import 'package:hello_chat/features/chat/presentation/conversations/widgets/conversation_tile.dart';

/// The chats tab.
///
/// Renders whatever `ConversationsCubit` holds and turns gestures into cubit
/// calls. It owns no chat data of its own — the previous version filtered a
/// global mock list in a field initialiser, which meant the list could never
/// change after first build.
class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConversationsCubit>();

    // A failure that arrives while rows are already on screen does not replace
    // them — the stale list is still more useful than an error page — but it
    // must not pass silently either, or the user is left reading data that
    // stopped updating.
    return BlocListener<ConversationsCubit, ConversationsState>(
      listenWhen: (previous, current) =>
          current.hasFailed &&
          current.source.isNotEmpty &&
          current.failure != previous.failure,
      listener: (context, state) => context.showFailure(state.failure!),
      child: AdaptiveContent(
        child: Column(
          children: [
            AppSearchField(
              controller: _searchController,
              hintText: context.l10n.conversationsSearchHint,
              onChanged: cubit.search,
            ),
            // Rebuilds only when the selected filter changes, not on every
            // keystroke in the field above it.
            BlocSelector<ConversationsCubit, ConversationsState,
                ConversationFilter>(
              selector: (state) => state.query.filter,
              builder: (context, filter) => ConversationFilterBar(
                selected: filter,
                onSelected: cubit.filterBy,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: BlocBuilder<ConversationsCubit, ConversationsState>(
                builder: _buildBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ConversationsState state) {
    // Only show placeholders on a cold start. A refresh with data already on
    // screen keeps that data visible instead of flashing back to skeletons.
    if (state.isBusy && state.source.isEmpty) {
      return const ListSkeleton();
    }

    if (state.hasFailed && state.source.isEmpty) {
      return ErrorStateView(
        failure: state.failure!,
        onRetry: () => unawaited(context.read<ConversationsCubit>().load()),
      );
    }

    if (state.isEmpty) return _EmptyList(query: state.query);

    return _ConversationList(conversations: state.visible);
  }
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({required this.conversations});

  final List<Conversation> conversations;

  @override
  Widget build(BuildContext context) {
    // One formatter for the whole list; each row would otherwise build its own
    // locale-aware `DateFormat`.
    final formatter = TimestampFormatter(
      l10n: context.l10n,
      localeName: Localizations.localeOf(context).toLanguageTag(),
    );

    return RefreshIndicator(
      onRefresh: context.read<ConversationsCubit>().load,
      child: ListView.separated(
        // Keeps pull-to-refresh working even when the list is too short to
        // scroll on its own.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: conversations.length,
        separatorBuilder: (_, __) => const Divider(
          indent: AppSpacing.huge + AppSpacing.xl,
          height: 0,
        ),
        itemBuilder: (context, index) {
          final conversation = conversations[index];
          return _SwipeToArchive(
            conversation: conversation,
            child: ConversationTile(
              conversation: conversation,
              formatter: formatter,
              onTap: () => context.push(AppRoutes.thread(conversation.id)),
              onLongPress: () =>
                  unawaited(_openActions(context, conversation)),
            ),
          );
        },
      ),
    );
  }
}

class _SwipeToArchive extends StatelessWidget {
  const _SwipeToArchive({required this.conversation, required this.child});

  final Conversation conversation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(conversation.id),
      // Archive only. Deleting a conversation is destructive and belongs behind
      // the long-press menu with a confirmation, not one careless swipe.
      direction: DismissDirection.startToEnd,
      background: const _ArchiveBackground(),
      confirmDismiss: (_) async {
        await _archive(_ActionScope.of(context), conversation);
        // Always false: the row disappears because the repository stream
        // re-emits without it, so the list has exactly one source of truth.
        return false;
      },
      child: child,
    );
  }
}

class _ArchiveBackground extends StatelessWidget {
  const _ArchiveBackground();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.chatColors.archiveAction,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Icon(
            Icons.archive_rounded,
            color: context.colors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.query});

  final ConversationQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return EmptyStateView(
      icon: query.isNarrowed
          ? Icons.search_off_rounded
          : Icons.forum_outlined,
      title: query.isNarrowed
          ? l10n.conversationsNoResultsTitle
          : l10n.conversationsEmptyTitle,
      message: query.isSearching
          ? l10n.conversationsNoResultsBody(query.searchTerm)
          : l10n.conversationsEmptyBody,
    );
  }
}

// --- Actions ---------------------------------------------------------------

/// Everything a row action needs in order to report its own outcome.
///
/// Captured before any `await`, because the row that triggered the action is
/// often destroyed by it — archiving or deleting a conversation removes the very
/// widget whose `BuildContext` would otherwise be used to show the result.
class _ActionScope {
  const _ActionScope(this.cubit, this.messenger, this.l10n);

  factory _ActionScope.of(BuildContext context) => _ActionScope(
        context.read<ConversationsCubit>(),
        ScaffoldMessenger.of(context),
        context.l10n,
      );

  final ConversationsCubit cubit;
  final ScaffoldMessengerState messenger;
  final AppLocalizations l10n;

  /// Reports a failed command and stays quiet on success — the list updating
  /// is confirmation enough.
  Future<void> report(Future<Result<void>> command) async {
    if (await command case Failed(:final failure)) {
      messenger.showFailure(failure, l10n);
    }
  }
}

Future<void> _openActions(
  BuildContext context,
  Conversation conversation,
) async {
  final scope = _ActionScope.of(context);
  final action = await showConversationActions(context, conversation);
  if (action == null) return;

  switch (action) {
    case ConversationAction.togglePin:
      await scope.report(scope.cubit.togglePinned(conversation));
    case ConversationAction.toggleMute:
      await scope.report(scope.cubit.toggleMuted(conversation));
    case ConversationAction.markAsRead:
      await scope.report(scope.cubit.markAsRead(conversation));
    case ConversationAction.archive:
      await _archive(scope, conversation);
    case ConversationAction.delete:
      if (!context.mounted) return;
      await _confirmDelete(context, scope, conversation);
  }
}

Future<void> _archive(_ActionScope scope, Conversation conversation) async {
  final result = await scope.cubit.archive(conversation);

  switch (result) {
    case Failed(:final failure):
      scope.messenger.showFailure(failure, scope.l10n);
    case Success():
      scope.messenger.showMessage(
        scope.l10n.conversationArchived(conversation.title),
        // Archiving is reversible, so offer the reversal after the fact rather
        // than a confirmation prompt before it.
        action: SnackBarAction(
          label: scope.l10n.actionUndo,
          onPressed: () => unawaited(scope.cubit.unarchive(conversation)),
        ),
      );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  _ActionScope scope,
  Conversation conversation,
) async {
  final confirmed = await showConfirmationDialog(
    context,
    title: scope.l10n.deleteConversationTitle,
    message: scope.l10n.deleteConversationBody(conversation.title),
    confirmLabel: scope.l10n.actionDelete,
  );
  if (!confirmed) return;

  await scope.report(scope.cubit.delete(conversation));
}
