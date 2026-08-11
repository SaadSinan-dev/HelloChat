import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('applyQuery filtering', () {
    test('excludes archived conversations from every filter', () {
      final source = [
        conversation(id: 'visible'),
        conversation(id: 'hidden', isArchived: true),
      ];

      for (final filter in ConversationFilter.values) {
        final result = source.applyQuery(ConversationQuery(filter: filter));
        expect(
          result.map((c) => c.id),
          isNot(contains('hidden')),
          reason: 'archived leaked through $filter',
        );
      }
    });

    test('unread filter keeps only conversations with unread messages', () {
      final source = [
        conversation(id: 'read'),
        conversation(id: 'unread', unreadCount: 3),
      ];

      final result = source.applyQuery(
        const ConversationQuery(filter: ConversationFilter.unread),
      );

      expect(result.map((c) => c.id), ['unread']);
    });

    test('groups filter keeps only group conversations', () {
      final source = [
        conversation(id: 'direct'),
        conversation(id: 'group', isGroup: true),
      ];

      final result = source.applyQuery(
        const ConversationQuery(filter: ConversationFilter.groups),
      );

      expect(result.map((c) => c.id), ['group']);
    });
  });

  group('applyQuery search', () {
    test('matches the title case-insensitively', () {
      final source = [
        conversation(id: 'a', title: 'Ahmed Al-Hassan'),
        conversation(id: 'b', title: 'Work Team'),
      ];

      final result = source.applyQuery(
        const ConversationQuery(searchTerm: 'ahMEd'),
      );

      expect(result.map((c) => c.id), ['a']);
    });

    test('matches the last message body, not just the title', () {
      final source = [
        conversation(
          id: 'a',
          title: 'Ahmed',
          lastMessage: message(body: 'the build is ready'),
        ),
        conversation(id: 'b', title: 'Omar'),
      ];

      final result = source.applyQuery(
        const ConversationQuery(searchTerm: 'build'),
      );

      expect(result.map((c) => c.id), ['a']);
    });

    test('ignores surrounding whitespace in the term', () {
      final source = [conversation(id: 'a', title: 'Ahmed')];

      final result = source.applyQuery(
        const ConversationQuery(searchTerm: '  ahmed  '),
      );

      expect(result, hasLength(1));
    });

    test('combines with the active filter rather than replacing it', () {
      final source = [
        conversation(id: 'a', title: 'Work Team', isGroup: true),
        conversation(id: 'b', title: 'Work Buddy'),
      ];

      final result = source.applyQuery(
        const ConversationQuery(
          filter: ConversationFilter.groups,
          searchTerm: 'work',
        ),
      );

      expect(result.map((c) => c.id), ['a']);
    });
  });

  group('applyQuery ordering', () {
    test('floats pinned conversations above more recent unpinned ones', () {
      final source = [
        conversation(
          id: 'recent',
          updatedAt: DateTime(2026, 8, 10, 18),
        ),
        conversation(
          id: 'pinned',
          updatedAt: DateTime(2026, 8, 1),
          isPinned: true,
        ),
      ];

      final result = source.applyQuery(ConversationQuery.initial);

      expect(result.map((c) => c.id), ['pinned', 'recent']);
    });

    test('orders by most recent within the same pinned group', () {
      final source = [
        conversation(id: 'older', updatedAt: DateTime(2026, 8, 1)),
        conversation(id: 'newer', updatedAt: DateTime(2026, 8, 9)),
      ];

      final result = source.applyQuery(ConversationQuery.initial);

      expect(result.map((c) => c.id), ['newer', 'older']);
    });

    test('breaks timestamp ties by title so ordering stays stable', () {
      final sameMoment = DateTime(2026, 8, 10, 12);
      final source = [
        conversation(id: 'z', title: 'Zara', updatedAt: sameMoment),
        conversation(id: 'a', title: 'Adam', updatedAt: sameMoment),
      ];

      // Run twice: an unstable comparator can happen to be right once.
      expect(
        source.applyQuery(ConversationQuery.initial).map((c) => c.id),
        ['a', 'z'],
      );
      expect(
        source.reversed
            .toList()
            .applyQuery(ConversationQuery.initial)
            .map((c) => c.id),
        ['a', 'z'],
      );
    });

    test('does not mutate the source list', () {
      final source = [
        conversation(id: 'a', updatedAt: DateTime(2026, 8, 1)),
        conversation(id: 'b', updatedAt: DateTime(2026, 8, 9)),
      ];

      source.applyQuery(ConversationQuery.initial);

      expect(source.map((c) => c.id), ['a', 'b']);
    });
  });

  group('ConversationQuery', () {
    test('isNarrowed is false only for the untouched default', () {
      expect(ConversationQuery.initial.isNarrowed, isFalse);
      expect(
        const ConversationQuery(filter: ConversationFilter.unread).isNarrowed,
        isTrue,
      );
      expect(
        const ConversationQuery(searchTerm: 'a').isNarrowed,
        isTrue,
      );
    });

    test('a whitespace-only term does not count as searching', () {
      expect(const ConversationQuery(searchTerm: '   ').isSearching, isFalse);
    });
  });
}
