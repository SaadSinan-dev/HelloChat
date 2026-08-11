import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/presentation/thread/thread_items.dart';

enum ThreadStatus { initial, loading, ready, failure }

final class ThreadState extends Equatable {
  const ThreadState({
    this.status = ThreadStatus.initial,
    this.conversation,
    this.items = const [],
    this.messageCount = 0,
    this.replyingTo,
    this.failure,
  });

  final ThreadStatus status;

  /// Header details. Loaded before the messages so the app bar can render
  /// immediately instead of popping in once the thread arrives.
  final Conversation? conversation;

  /// Messages interleaved with day separators, oldest first.
  final List<ThreadItem> items;

  /// Tracked separately from `items.length`, which also counts separators.
  final int messageCount;

  /// The message the composer is quoting, if any.
  final Message? replyingTo;

  final Failure? failure;

  bool get isBusy =>
      status == ThreadStatus.initial || status == ThreadStatus.loading;

  bool get hasFailed => status == ThreadStatus.failure;

  bool get isEmpty => status == ThreadStatus.ready && messageCount == 0;

  ThreadState copyWith({
    ThreadStatus? status,
    Conversation? conversation,
    List<ThreadItem>? items,
    int? messageCount,
    Message? replyingTo,
    Failure? failure,
    bool clearReplyingTo = false,
    bool clearFailure = false,
  }) {
    return ThreadState(
      status: status ?? this.status,
      conversation: conversation ?? this.conversation,
      items: items ?? this.items,
      messageCount: messageCount ?? this.messageCount,
      replyingTo: clearReplyingTo ? null : (replyingTo ?? this.replyingTo),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
        status,
        conversation,
        items,
        messageCount,
        replyingTo,
        failure,
      ];
}
