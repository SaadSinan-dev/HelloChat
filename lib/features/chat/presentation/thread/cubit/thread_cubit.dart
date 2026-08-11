import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:hello_chat/features/chat/domain/usecases/delete_message.dart';
import 'package:hello_chat/features/chat/domain/usecases/get_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/manage_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/send_message.dart';
import 'package:hello_chat/features/chat/domain/usecases/watch_messages.dart';
import 'package:hello_chat/features/chat/presentation/thread/cubit/thread_state.dart';
import 'package:hello_chat/features/chat/presentation/thread/thread_items.dart';

/// Drives one conversation thread.
class ThreadCubit extends Cubit<ThreadState> {
  ThreadCubit({
    required this.conversationId,
    required WatchMessages watchMessages,
    required GetConversation getConversation,
    required SendMessage sendMessage,
    required DeleteMessage deleteMessage,
    required MarkConversationAsRead markConversationAsRead,
  })  : _watchMessages = watchMessages,
        _getConversation = getConversation,
        _sendMessage = sendMessage,
        _deleteMessage = deleteMessage,
        _markAsRead = markConversationAsRead,
        super(const ThreadState());

  final String conversationId;

  final WatchMessages _watchMessages;
  final GetConversation _getConversation;
  final SendMessage _sendMessage;
  final DeleteMessage _deleteMessage;
  final MarkConversationAsRead _markAsRead;

  StreamSubscription<Result<List<Message>>>? _subscription;

  Future<void> load() async {
    await _subscription?.cancel();
    if (isClosed) return;

    emit(state.copyWith(status: ThreadStatus.loading, clearFailure: true));

    // The header is fetched first so a deep link into this screen can render
    // the title and avatar without waiting for the message stream.
    final conversation = await _getConversation(conversationId);
    if (isClosed) return;

    switch (conversation) {
      case Failed(:final failure):
        emit(state.copyWith(status: ThreadStatus.failure, failure: failure));
        return;
      case Success(:final value):
        emit(state.copyWith(conversation: value));
    }

    // Opening a thread is what marks it read. A failure here is not worth
    // interrupting the user for — the badge simply stays until next time.
    unawaited(_markAsRead(conversationId));

    _subscription = _watchMessages(conversationId).listen(_onMessages);
  }

  void _onMessages(Result<List<Message>> result) {
    if (isClosed) return;

    switch (result) {
      case Success(:final value):
        emit(state.copyWith(
          status: ThreadStatus.ready,
          items: buildThreadItems(value),
          messageCount: value.length,
          clearFailure: true,
        ));
      case Failed(:final failure):
        emit(state.copyWith(status: ThreadStatus.failure, failure: failure));
    }
  }

  void startReplyTo(Message message) =>
      emit(state.copyWith(replyingTo: message));

  void cancelReply() => emit(state.copyWith(clearReplyingTo: true));

  /// Sends [text], quoting the pending reply if there is one.
  ///
  /// The reply banner is cleared only on success, so a rejected message does
  /// not silently lose the context the user attached to it.
  Future<Result<Message>> send(String text) async {
    final draft = MessageDraft(
      conversationId: conversationId,
      rawBody: text,
      quotedMessage: state.replyingTo,
    );

    final result = await _sendMessage(draft);
    if (isClosed) return result;

    if (result.isSuccess && state.replyingTo != null) {
      emit(state.copyWith(clearReplyingTo: true));
    }
    return result;
  }

  Future<Result<void>> deleteMessage(Message message) => _deleteMessage(
        conversationId: conversationId,
        messageId: message.id,
      );

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
