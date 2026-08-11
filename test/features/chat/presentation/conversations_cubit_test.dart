import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation_query.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';
import 'package:hello_chat/features/chat/domain/usecases/manage_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/watch_conversations.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_cubit.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late _MockChatRepository repository;

  final items = [
    conversation(id: 'a', title: 'Ahmed', updatedAt: DateTime(2026, 8, 10)),
    conversation(
      id: 'b',
      title: 'Work Team',
      updatedAt: DateTime(2026, 8, 9),
      unreadCount: 2,
      isGroup: true,
    ),
  ];

  ConversationsCubit buildCubit() => ConversationsCubit(
        watchConversations: WatchConversations(repository),
        setConversationPinned: SetConversationPinned(repository),
        setConversationMuted: SetConversationMuted(repository),
        setConversationArchived: SetConversationArchived(repository),
        markConversationAsRead: MarkConversationAsRead(repository),
        deleteConversation: DeleteConversation(repository),
      );

  setUp(() {
    repository = _MockChatRepository();
  });

  blocTest<ConversationsCubit, ConversationsState>(
    'emits loading then ready with the conversations',
    setUp: () {
      when(repository.watchConversations)
          .thenAnswer((_) => Stream.value(Success(items)));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ConversationsState>()
          .having((s) => s.status, 'status', ConversationsStatus.loading),
      isA<ConversationsState>()
          .having((s) => s.status, 'status', ConversationsStatus.ready)
          .having((s) => s.visible.map((c) => c.id), 'visible', ['a', 'b']),
    ],
  );

  blocTest<ConversationsCubit, ConversationsState>(
    'emits a failure state when the stream reports one',
    setUp: () {
      when(repository.watchConversations).thenAnswer(
        (_) => Stream.value(const Failed<List<Conversation>>(CacheFailure())),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<ConversationsState>()
          .having((s) => s.status, 'status', ConversationsStatus.failure)
          .having((s) => s.failure, 'failure', const CacheFailure()),
    ],
  );

  blocTest<ConversationsCubit, ConversationsState>(
    'filtering re-derives from memory without touching the repository again',
    setUp: () {
      when(repository.watchConversations)
          .thenAnswer((_) => Stream.value(Success(items)));
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      cubit.filterBy(ConversationFilter.unread);
    },
    verify: (_) {
      // The whole point of caching `source`: changing a chip must not
      // re-subscribe, or every filter tap would flash a loading state.
      verify(repository.watchConversations).called(1);
    },
    expect: () => [
      isA<ConversationsState>(),
      isA<ConversationsState>(),
      isA<ConversationsState>()
          .having((s) => s.visible.map((c) => c.id), 'visible', ['b'])
          .having((s) => s.status, 'stays ready', ConversationsStatus.ready),
    ],
  );

  blocTest<ConversationsCubit, ConversationsState>(
    'searching narrows the visible list but keeps the source intact',
    setUp: () {
      when(repository.watchConversations)
          .thenAnswer((_) => Stream.value(Success(items)));
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      cubit.search('work');
    },
    skip: 2,
    expect: () => [
      isA<ConversationsState>()
          .having((s) => s.visible.map((c) => c.id), 'visible', ['b'])
          .having((s) => s.source, 'source is untouched', hasLength(2)),
    ],
  );

  test('load cancels the previous subscription before resubscribing', () async {
    final abandoned = StreamController<Result<List<Conversation>>>();
    final current = StreamController<Result<List<Conversation>>>();
    var subscriptions = 0;
    when(repository.watchConversations).thenAnswer(
      (_) => subscriptions++ == 0 ? abandoned.stream : current.stream,
    );

    final cubit = buildCubit();
    await cubit.load();
    await cubit.load();

    // A retry that left the old subscription alive would let a stale source
    // keep writing over fresher state.
    abandoned.add(Success([conversation(id: 'stale')]));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, ConversationsStatus.loading);
    expect(cubit.state.visible, isEmpty);

    current.add(Success([conversation(id: 'fresh')]));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.visible.map((c) => c.id), ['fresh']);

    await cubit.close();
    await abandoned.close();
    await current.close();
  });

  group('commands', () {
    test('togglePinned inverts the current pin state', () async {
      when(repository.watchConversations)
          .thenAnswer((_) => const Stream.empty());
      when(() => repository.setConversationPinned(any(), isPinned: any(named: 'isPinned')))
          .thenAnswer((_) async => const Success(null));

      final cubit = buildCubit();
      await cubit.togglePinned(conversation(id: 'a'));

      verify(() => repository.setConversationPinned('a', isPinned: true))
          .called(1);
      await cubit.close();
    });

    test('returns the failure instead of emitting an error state', () async {
      when(repository.watchConversations)
          .thenAnswer((_) => Stream.value(Success(items)));
      when(() => repository.setConversationMuted(any(), isMuted: any(named: 'isMuted')))
          .thenAnswer((_) async => const Failed<void>(NetworkFailure()));

      final cubit = buildCubit();
      await cubit.load();
      final result = await cubit.toggleMuted(conversation(id: 'a'));

      expect(result.failureOrNull, const NetworkFailure());
      // A failed command must not replace a perfectly good list with an
      // error screen.
      expect(cubit.state.status, ConversationsStatus.ready);
      await cubit.close();
    });
  });
}
