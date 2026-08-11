import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/utils/timestamp_formatter.dart';
import 'package:hello_chat/core/widgets/adaptive_content.dart';
import 'package:hello_chat/core/widgets/confirm_dialog.dart';
import 'package:hello_chat/core/widgets/state_views.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/presentation/thread/cubit/thread_cubit.dart';
import 'package:hello_chat/features/chat/presentation/thread/cubit/thread_state.dart';
import 'package:hello_chat/features/chat/presentation/thread/thread_items.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/day_separator.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/message_actions_sheet.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/message_bubble.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/message_composer.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/reply_banner.dart';
import 'package:hello_chat/features/chat/presentation/thread/widgets/thread_app_bar.dart';

/// A single conversation.
class ThreadPage extends StatefulWidget {
  const ThreadPage({super.key});

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  // Owned here rather than in the composer so that a reply can move focus into
  // the field, and a successful send can clear it.
  final TextEditingController _composerController = TextEditingController();
  final FocusNode _composerFocus = FocusNode();

  @override
  void dispose() {
    _composerController.dispose();
    _composerFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.chatColors.chatBackground,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        // Rebuilds only when the header details change, not on every message.
        child: BlocSelector<ThreadCubit, ThreadState, Conversation?>(
          selector: (state) => state.conversation,
          builder: (context, conversation) =>
              ThreadAppBar(conversation: conversation),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AdaptiveContent(
              child: BlocBuilder<ThreadCubit, ThreadState>(
                builder: _buildMessages,
              ),
            ),
          ),
          BlocSelector<ThreadCubit, ThreadState, _ReplyTarget?>(
            selector: _replyTarget,
            builder: (context, target) {
              if (target == null) return const SizedBox.shrink();
              return AdaptiveContent(
                child: ReplyBanner(
                  message: target.message,
                  authorName: target.authorName(context),
                  onCancel: context.read<ThreadCubit>().cancelReply,
                ),
              );
            },
          ),
          // Outside every builder: the composer holds the user's draft, and
          // must not be rebuilt by unrelated state changes.
          AdaptiveContent(
            child: MessageComposer(
              controller: _composerController,
              focusNode: _composerFocus,
              onSend: () => unawaited(_send()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(BuildContext context, ThreadState state) {
    if (state.isBusy && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.hasFailed && state.items.isEmpty) {
      return ErrorStateView(
        failure: state.failure!,
        onRetry: () => unawaited(context.read<ThreadCubit>().load()),
      );
    }

    if (state.isEmpty) {
      return EmptyStateView(
        icon: Icons.chat_bubble_outline_rounded,
        title: context.l10n.threadEmptyTitle,
        message: context.l10n.threadEmptyBody,
      );
    }

    final formatter = TimestampFormatter(
      l10n: context.l10n,
      localeName: Localizations.localeOf(context).toLanguageTag(),
    );
    final isGroup = state.conversation?.isGroup ?? false;

    return ListView.builder(
      // Reversed so newly sent messages appear at the bottom without any
      // scroll-position arithmetic. The previous implementation called
      // `jumpTo(maxScrollExtent)` from a post-frame callback, which fought the
      // keyboard and lost.
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      itemCount: state.items.length,
      itemBuilder: (context, index) {
        final item = state.items[state.items.length - 1 - index];

        return switch (item) {
          ThreadDaySeparator(:final day) => DaySeparator(
              key: ValueKey('day-$day'),
              day: day,
              formatter: formatter,
            ),
          ThreadMessageItem() => MessageBubble(
              key: ValueKey(item.message.id),
              item: item,
              formatter: formatter,
              isGroup: isGroup,
              onLongPress: () => unawaited(_openMessageActions(item.message)),
            ),
        };
      },
    );
  }

  Future<void> _send() async {
    final cubit = context.read<ThreadCubit>();
    final result = await cubit.send(_composerController.text);
    if (!mounted) return;

    switch (result) {
      case Success():
        // Cleared only after the message is accepted, so a rejected draft is
        // never lost.
        _composerController.clear();
      case Failed(:final failure):
        context.showFailure(failure);
    }
  }

  Future<void> _openMessageActions(Message message) async {
    final cubit = context.read<ThreadCubit>();
    final l10n = context.l10n;

    unawaited(HapticFeedback.mediumImpact());
    final action = await showMessageActions(context, message);
    if (action == null || !mounted) return;

    switch (action) {
      case MessageAction.reply:
        cubit.startReplyTo(message);
        _composerFocus.requestFocus();

      case MessageAction.copy:
        await Clipboard.setData(ClipboardData(text: message.body));
        if (!mounted) return;
        context.showMessage(l10n.messageCopied);

      case MessageAction.delete:
        final confirmed = await showConfirmationDialog(
          context,
          title: l10n.deleteMessageTitle,
          message: l10n.deleteMessageBody,
          confirmLabel: l10n.actionDelete,
        );
        if (!confirmed || !mounted) return;

        final result = await cubit.deleteMessage(message);
        if (!mounted) return;
        if (result case Failed(:final failure)) context.showFailure(failure);
    }
  }
}

/// The pending reply, paired with the conversation it belongs to so the banner
/// can name the author without a second lookup.
class _ReplyTarget {
  const _ReplyTarget(this.message, this.conversationTitle);

  final Message message;
  final String conversationTitle;

  String authorName(BuildContext context) =>
      message.isOutgoing ? context.l10n.youPrefix : (message.senderName ?? conversationTitle);

  @override
  bool operator ==(Object other) =>
      other is _ReplyTarget &&
      other.message == message &&
      other.conversationTitle == conversationTitle;

  @override
  int get hashCode => Object.hash(message, conversationTitle);
}

_ReplyTarget? _replyTarget(ThreadState state) {
  final message = state.replyingTo;
  if (message == null) return null;
  return _ReplyTarget(message, state.conversation?.title ?? '');
}
