import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';

void main() {
  MessageDraft draft(String body) =>
      MessageDraft(conversationId: 'c1', rawBody: body);

  group('body normalisation', () {
    test('trims surrounding whitespace', () {
      expect(draft('  hello  ').body, 'hello');
    });

    test('preserves internal whitespace and newlines', () {
      expect(draft(' a\n b ').body, 'a\n b');
    });
  });

  group('validate', () {
    test('rejects an empty body', () {
      final result = draft('').validate();

      expect(result, isA<Failed<MessageDraft>>());
      expect(result.failureOrNull, const ValidationFailure(EmptyMessage()));
    });

    test('rejects a body that is only whitespace', () {
      expect(draft('   \n\t ').validate().failureOrNull,
          const ValidationFailure(EmptyMessage()));
    });

    test('accepts a body exactly at the limit', () {
      final atLimit = 'a' * MessageDraft.maxLength;

      expect(draft(atLimit).validate().isSuccess, isTrue);
    });

    test('rejects a body one character over the limit', () {
      final overLimit = 'a' * (MessageDraft.maxLength + 1);

      expect(
        draft(overLimit).validate().failureOrNull,
        const ValidationFailure(MessageTooLong(MessageDraft.maxLength)),
      );
    });

    test('measures the trimmed body, not the raw input', () {
      // Padding an at-limit body with spaces must still pass, because the
      // spaces are never sent.
      final padded = '  ${'a' * MessageDraft.maxLength}  ';

      expect(draft(padded).validate().isSuccess, isTrue);
    });
  });

  group('isSendable', () {
    test('agrees with validate across the boundary cases', () {
      final cases = [
        '',
        '   ',
        'ok',
        'a' * MessageDraft.maxLength,
        'a' * (MessageDraft.maxLength + 1),
      ];

      for (final body in cases) {
        expect(
          draft(body).isSendable,
          draft(body).validate().isSuccess,
          reason: 'the send button and the domain rule disagree for '
              '${body.length} characters',
        );
      }
    });
  });
}
