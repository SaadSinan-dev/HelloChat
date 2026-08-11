import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';

enum ConversationsStatus { initial, loading, ready, failure }

/// State of the conversation list screen.
///
/// A single class with a status rather than a sealed hierarchy, because the
/// screen legitimately needs to hold data *and* a status at once — showing the
/// existing list while a refresh is in flight is normal, and sealed states make
/// that awkward to express.
final class ConversationsState extends Equatable {
  const ConversationsState({
    this.status = ConversationsStatus.initial,
    this.source = const [],
    this.visible = const [],
    this.query = ConversationQuery.initial,
    this.failure,
  });

  final ConversationsStatus status;

  /// Everything the repository last emitted, unfiltered.
  ///
  /// Retained so that changing a filter chip re-derives [visible] locally
  /// instead of re-hitting the data source.
  final List<Conversation> source;

  /// What the list actually renders: [source] with the query applied.
  ///
  /// Precomputed on change rather than derived in `build`, so scrolling does
  /// not re-sort the list on every frame.
  final List<Conversation> visible;

  final ConversationQuery query;
  final Failure? failure;

  bool get isBusy =>
      status == ConversationsStatus.initial ||
      status == ConversationsStatus.loading;

  bool get hasFailed => status == ConversationsStatus.failure;

  bool get isEmpty =>
      status == ConversationsStatus.ready && visible.isEmpty;

  /// Empty because the user narrowed the list, not because there is no data.
  /// Drives the difference between "no chats yet" and "nothing matched".
  bool get isEmptyDueToQuery => isEmpty && query.isNarrowed;

  ConversationsState copyWith({
    ConversationsStatus? status,
    List<Conversation>? source,
    List<Conversation>? visible,
    ConversationQuery? query,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ConversationsState(
      status: status ?? this.status,
      source: source ?? this.source,
      visible: visible ?? this.visible,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, source, visible, query, failure];
}
