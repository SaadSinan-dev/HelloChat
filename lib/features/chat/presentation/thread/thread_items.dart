import 'package:equatable/equatable.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// A row in the thread: either a message or the date heading above a day's
/// first message.
sealed class ThreadItem extends Equatable {
  const ThreadItem();
}

final class ThreadDaySeparator extends ThreadItem {
  const ThreadDaySeparator(this.day);

  final DateTime day;

  @override
  List<Object?> get props => [day];
}

final class ThreadMessageItem extends ThreadItem {
  const ThreadMessageItem({
    required this.message,
    required this.isFirstInGroup,
    required this.isLastInGroup,
  });

  final Message message;

  /// True when the previous row is a different author or a different day.
  /// Used to show the sender's name once per run in group chats.
  final bool isFirstInGroup;

  /// True when the next row is a different author or a different day.
  /// Only the last bubble in a run gets the pointed tail corner.
  final bool isLastInGroup;

  @override
  List<Object?> get props => [message, isFirstInGroup, isLastInGroup];
}

/// Turns a chronological message list into renderable rows.
///
/// A pure function, so the grouping rules — which are easy to get subtly wrong
/// around day boundaries — are unit testable without building a widget tree.
/// Runs in the cubit rather than in `build` so scrolling never recomputes it.
List<ThreadItem> buildThreadItems(List<Message> messages) {
  final items = <ThreadItem>[];

  for (var index = 0; index < messages.length; index++) {
    final message = messages[index];
    final previous = index > 0 ? messages[index - 1] : null;
    final next = index < messages.length - 1 ? messages[index + 1] : null;

    final startsNewDay = previous == null || !_sameDay(previous.sentAt, message.sentAt);
    if (startsNewDay) {
      items.add(ThreadDaySeparator(_dayOf(message.sentAt)));
    }

    items.add(
      ThreadMessageItem(
        message: message,
        isFirstInGroup: startsNewDay || !_sameAuthor(previous, message),
        isLastInGroup: next == null ||
            !_sameDay(message.sentAt, next.sentAt) ||
            !_sameAuthor(message, next),
      ),
    );
  }

  return items;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime _dayOf(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Two messages are from the same author when they share a direction and, in a
/// group chat, a sender name.
bool _sameAuthor(Message? a, Message? b) {
  if (a == null || b == null) return false;
  return a.isOutgoing == b.isOutgoing && a.senderName == b.senderName;
}
