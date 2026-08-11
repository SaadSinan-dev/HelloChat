import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';
import 'package:hello_chat/features/chat/domain/usecases/send_message.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';

class _MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late _MockChatRepository repository;
  late SendMessage sendMessage;

  setUpAll(() {
    registerFallbackValue(
      const MessageDraft(conversationId: 'c1', rawBody: 'fallback'),
    );
  });

  setUp(() {
    repository = _MockChatRepository();
    sendMessage = SendMessage(repository);
  });

  test('does not reach storage when the draft is invalid', () async {
    const draft = MessageDraft(conversationId: 'c1', rawBody: '   ');

    final result = await sendMessage(draft);

    expect(result.failureOrNull, const ValidationFailure(EmptyMessage()));
    // The important half: an invalid message must never be written, no matter
    // which call site produced it.
    verifyNever(() => repository.sendMessage(any()));
  });

  test('reports the length rule without reaching storage', () async {
    final draft = MessageDraft(
      conversationId: 'c1',
      rawBody: 'a' * (MessageDraft.maxLength + 1),
    );

    final result = await sendMessage(draft);

    expect(
      result.failureOrNull,
      const ValidationFailure(MessageTooLong(MessageDraft.maxLength)),
    );
    verifyNever(() => repository.sendMessage(any()));
  });

  test('delegates a valid draft and returns the stored message', () async {
    const draft = MessageDraft(conversationId: 'c1', rawBody: '  hello  ');
    final stored = message(id: 'm9', body: 'hello', isOutgoing: true);
    when(() => repository.sendMessage(any()))
        .thenAnswer((_) async => Success(stored));

    final result = await sendMessage(draft);

    expect(result.valueOrNull, stored);
    verify(() => repository.sendMessage(draft)).called(1);
  });

  test('propagates a storage failure unchanged', () async {
    const draft = MessageDraft(conversationId: 'c1', rawBody: 'hello');
    when(() => repository.sendMessage(any()))
        .thenAnswer((_) async => const Failed<Message>(NetworkFailure()));

    final result = await sendMessage(draft);

    expect(result.failureOrNull, const NetworkFailure());
  });
}
