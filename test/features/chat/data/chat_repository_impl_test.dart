import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:hello_chat/features/chat/data/models/conversation_model.dart';
import 'package:hello_chat/features/chat/data/models/conversation_snapshot.dart';
import 'package:hello_chat/features/chat/data/models/message_model.dart';
import 'package:hello_chat/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:mocktail/mocktail.dart';

class _MockDataSource extends Mock implements ChatLocalDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockDataSource dataSource;
  late ChatRepositoryImpl repository;

  final sentAt = DateTime(2026, 8, 10, 12);

  setUpAll(() {
    registerFallbackValue(
      MessageModel(
        id: 'x',
        conversationId: 'c1',
        body: 'x',
        sentAt: DateTime(2026),
        isOutgoing: true,
        status: MessageDeliveryStatus.sent,
      ),
    );
  });

  setUp(() {
    dataSource = _MockDataSource();
    repository = ChatRepositoryImpl(
      dataSource: dataSource,
      logger: _MockLogger(),
      clock: () => sentAt,
      idGenerator: () => 'generated-id',
    );
  });

  group('watchConversations', () {
    test('joins each conversation with its last message', () async {
      when(dataSource.watchConversations).thenAnswer(
        (_) => Stream.value([
          ConversationSnapshot(
            conversation: ConversationModel(
              id: 'c1',
              title: 'Ahmed',
              updatedAt: sentAt,
            ),
            lastMessage: MessageModel(
              id: 'm1',
              conversationId: 'c1',
              body: 'Hello',
              sentAt: sentAt,
              isOutgoing: false,
              status: MessageDeliveryStatus.sent,
            ),
          ),
        ]),
      );

      final result = await repository.watchConversations().first;
      final conversations = result.valueOrNull!;

      expect(conversations.single.title, 'Ahmed');
      expect(conversations.single.lastMessage?.body, 'Hello');
    });

    test('tolerates a conversation with no messages', () async {
      when(dataSource.watchConversations).thenAnswer(
        (_) => Stream.value([
          ConversationSnapshot(
            conversation: ConversationModel(
              id: 'c1',
              title: 'Empty',
              updatedAt: sentAt,
            ),
          ),
        ]),
      );

      final result = await repository.watchConversations().first;

      expect(result.valueOrNull!.single.lastMessage, isNull);
    });

    test('converts a thrown data-layer fault into a typed failure', () async {
      when(dataSource.watchConversations).thenAnswer(
        (_) => Stream.error(const CacheException()),
      );

      final result = await repository.watchConversations().first;

      // The UI must never see a CacheException.
      expect(result.failureOrNull, const CacheFailure());
    });

    test('converts an unrecognised error into UnexpectedFailure', () async {
      when(dataSource.watchConversations)
          .thenAnswer((_) => Stream.error(StateError('boom')));

      final result = await repository.watchConversations().first;

      expect(result.failureOrNull, const UnexpectedFailure());
    });
  });

  group('getConversation', () {
    test('maps a missing conversation to NotFoundFailure', () async {
      when(() => dataSource.getConversation(any()))
          .thenThrow(const NotFoundException());

      final result = await repository.getConversation('missing');

      expect(result.failureOrNull, const NotFoundFailure());
    });
  });

  group('sendMessage', () {
    test('stamps the message with the injected clock and id', () async {
      when(() => dataSource.appendMessage(any()))
          .thenAnswer((invocation) async =>
              invocation.positionalArguments.first as MessageModel);

      final result = await repository.sendMessage(
        const MessageDraft(conversationId: 'c1', rawBody: '  hi  '),
      );

      final sent = result.valueOrNull!;
      expect(sent.id, 'generated-id');
      expect(sent.sentAt, sentAt);
      // Stored trimmed, so the whitespace never reaches the wire.
      expect(sent.body, 'hi');
      expect(sent.isOutgoing, isTrue);
      expect(sent.status, MessageDeliveryStatus.sent);
    });

    test('carries the quoted message as a snapshot', () async {
      when(() => dataSource.appendMessage(any()))
          .thenAnswer((invocation) async =>
              invocation.positionalArguments.first as MessageModel);

      final quoted = Message(
        id: 'm1',
        conversationId: 'c1',
        body: 'original text',
        sentAt: sentAt,
        isOutgoing: false,
      );

      final result = await repository.sendMessage(
        MessageDraft(
          conversationId: 'c1',
          rawBody: 'reply',
          quotedMessage: quoted,
        ),
      );

      expect(result.valueOrNull!.quotedMessageId, 'm1');
      expect(result.valueOrNull!.quotedPreview, 'original text');
    });
  });

  group('startDirectConversation', () {
    test('derives a stable id from the contact id', () async {
      when(
        () => dataSource.ensureConversation(
          conversationId: any(named: 'conversationId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer(
        (_) async =>
            ConversationModel(id: 'dm_c7', title: 'Layla', updatedAt: sentAt),
      );

      await repository.startDirectConversation(
        contactId: 'c7',
        title: 'Layla',
      );

      // Deterministic, so opening the same contact twice reuses one thread.
      verify(
        () => dataSource.ensureConversation(
          conversationId: 'dm_c7',
          title: 'Layla',
        ),
      ).called(1);
    });
  });
}
