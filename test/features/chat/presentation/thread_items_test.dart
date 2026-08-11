import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/features/chat/presentation/thread/thread_items.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('day separators', () {
    test('inserts one before the first message', () {
      final items = buildThreadItems([
        message(id: 'm1', sentAt: DateTime(2026, 8, 10, 9)),
      ]);

      expect(items.first, isA<ThreadDaySeparator>());
      expect(items, hasLength(2));
    });

    test('inserts one at each day change and nowhere else', () {
      final items = buildThreadItems([
        message(id: 'm1', sentAt: DateTime(2026, 8, 9, 9)),
        message(id: 'm2', sentAt: DateTime(2026, 8, 9, 23, 59)),
        message(id: 'm3', sentAt: DateTime(2026, 8, 10, 0, 1)),
      ]);

      expect(items.whereType<ThreadDaySeparator>(), hasLength(2));
    });

    test('normalises the separator to midnight of that day', () {
      final items = buildThreadItems([
        message(sentAt: DateTime(2026, 8, 10, 17, 42)),
      ]);

      final separator = items.first as ThreadDaySeparator;
      expect(separator.day, DateTime(2026, 8, 10));
    });

    test('returns nothing for an empty thread', () {
      expect(buildThreadItems([]), isEmpty);
    });
  });

  group('author grouping', () {
    test('marks a lone message as both first and last in its group', () {
      final items = buildThreadItems([message()]);

      final item = items.last as ThreadMessageItem;
      expect(item.isFirstInGroup, isTrue);
      expect(item.isLastInGroup, isTrue);
    });

    test('groups a run from the same author', () {
      final items = buildThreadItems([
        message(id: 'm1', sentAt: DateTime(2026, 8, 10, 9)),
        message(id: 'm2', sentAt: DateTime(2026, 8, 10, 9, 1)),
        message(id: 'm3', sentAt: DateTime(2026, 8, 10, 9, 2)),
      ]).whereType<ThreadMessageItem>().toList();

      expect(
        items.map((i) => (i.isFirstInGroup, i.isLastInGroup)),
        [(true, false), (false, false), (false, true)],
      );
    });

    test('breaks the group when the direction changes', () {
      final items = buildThreadItems([
        message(id: 'm1', sentAt: DateTime(2026, 8, 10, 9)),
        message(
          id: 'm2',
          sentAt: DateTime(2026, 8, 10, 9, 1),
          isOutgoing: true,
        ),
      ]).whereType<ThreadMessageItem>().toList();

      expect(items[0].isLastInGroup, isTrue);
      expect(items[1].isFirstInGroup, isTrue);
    });

    test('breaks the group when the sender changes within a group chat', () {
      final items = buildThreadItems([
        message(id: 'm1', senderName: 'Sara', sentAt: DateTime(2026, 8, 10, 9)),
        message(
          id: 'm2',
          senderName: 'Omar',
          sentAt: DateTime(2026, 8, 10, 9, 1),
        ),
      ]).whereType<ThreadMessageItem>().toList();

      expect(items[0].isLastInGroup, isTrue);
      expect(items[1].isFirstInGroup, isTrue);
    });

    test('breaks the group across a day boundary even for one author', () {
      final items = buildThreadItems([
        message(id: 'm1', sentAt: DateTime(2026, 8, 9, 23, 58)),
        message(id: 'm2', sentAt: DateTime(2026, 8, 10, 0, 2)),
      ]).whereType<ThreadMessageItem>().toList();

      expect(items[0].isLastInGroup, isTrue);
      expect(items[1].isFirstInGroup, isTrue);
    });
  });

  test('preserves the incoming order', () {
    final items = buildThreadItems([
      message(id: 'm1', sentAt: DateTime(2026, 8, 10, 9)),
      message(id: 'm2', sentAt: DateTime(2026, 8, 10, 10)),
    ]).whereType<ThreadMessageItem>().toList();

    expect(items.map((i) => i.message.id), ['m1', 'm2']);
  });
}
