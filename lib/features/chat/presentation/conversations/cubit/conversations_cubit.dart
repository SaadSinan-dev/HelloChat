import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';
import 'package:hello_chat/features/chat/domain/usecases/manage_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/watch_conversations.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_state.dart';

/// Drives the conversation list: subscription lifecycle, query state, and the
/// per-row commands.
///
/// It depends on use cases rather than on `ChatRepository` so that the screen
/// is handed exactly the capabilities it needs and no more.
class ConversationsCubit extends Cubit<ConversationsState> {
  ConversationsCubit({
    required WatchConversations watchConversations,
    required SetConversationPinned setConversationPinned,
    required SetConversationMuted setConversationMuted,
    required SetConversationArchived setConversationArchived,
    required MarkConversationAsRead markConversationAsRead,
    required DeleteConversation deleteConversation,
  })  : _watchConversations = watchConversations,
        _setPinned = setConversationPinned,
        _setMuted = setConversationMuted,
        _setArchived = setConversationArchived,
        _markAsRead = markConversationAsRead,
        _deleteConversation = deleteConversation,
        super(const ConversationsState());

  final WatchConversations _watchConversations;
  final SetConversationPinned _setPinned;
  final SetConversationMuted _setMuted;
  final SetConversationArchived _setArchived;
  final MarkConversationAsRead _markAsRead;
  final DeleteConversation _deleteConversation;

  StreamSubscription<Result<List<Conversation>>>? _subscription;

  /// Subscribes to the conversation stream. Safe to call again to retry after a
  /// failure — the previous subscription is torn down first, so retrying never
  /// leaves two live listeners writing to the same state.
  Future<void> load() async {
    await _subscription?.cancel();
    if (isClosed) return;

    emit(state.copyWith(
      status: ConversationsStatus.loading,
      clearFailure: true,
    ));

    _subscription = _watchConversations().listen(_onResult);
  }

  void _onResult(Result<List<Conversation>> result) {
    // The stream can deliver one last event between `close()` and the
    // cancellation completing; emitting then would throw.
    if (isClosed) return;

    switch (result) {
      case Success(:final value):
        emit(state.copyWith(
          status: ConversationsStatus.ready,
          source: value,
          visible: value.applyQuery(state.query),
          clearFailure: true,
        ));
      case Failed(:final failure):
        emit(state.copyWith(
          status: ConversationsStatus.failure,
          failure: failure,
        ));
    }
  }

  void search(String term) => _apply(state.query.copyWith(searchTerm: term));

  void filterBy(ConversationFilter filter) =>
      _apply(state.query.copyWith(filter: filter));

  /// Re-derives the visible list from data already in memory. No I/O, so
  /// typing in the search field never shows a loading state.
  void _apply(ConversationQuery query) {
    emit(state.copyWith(
      query: query,
      visible: state.source.applyQuery(query),
    ));
  }

  /// Commands return their [Result] to the caller instead of emitting an error
  /// state: a failed pin should raise a snackbar, not replace the whole list
  /// with an error screen. The widget decides how to surface it.
  ///
  /// The list itself needs no manual refresh — the repository stream re-emits
  /// after every successful write.
  Future<Result<void>> togglePinned(Conversation conversation) =>
      _setPinned(conversation.id, isPinned: !conversation.isPinned);

  Future<Result<void>> toggleMuted(Conversation conversation) =>
      _setMuted(conversation.id, isMuted: !conversation.isMuted);

  Future<Result<void>> archive(Conversation conversation) =>
      _setArchived(conversation.id, isArchived: true);

  Future<Result<void>> unarchive(Conversation conversation) =>
      _setArchived(conversation.id, isArchived: false);

  Future<Result<void>> markAsRead(Conversation conversation) =>
      _markAsRead(conversation.id);

  Future<Result<void>> delete(Conversation conversation) =>
      _deleteConversation(conversation.id);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
