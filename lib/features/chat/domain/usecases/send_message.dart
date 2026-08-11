import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Validates a draft and, only if it passes, hands it to storage.
///
/// The guard belongs here rather than in the composer: a widget can disable its
/// send button, but nothing stops another call site from bypassing it. This is
/// the choke point every send must pass through.
final class SendMessage {
  const SendMessage(this._repository);

  final ChatRepository _repository;

  Future<Result<Message>> call(MessageDraft draft) async {
    if (draft.validate() case Failed<MessageDraft>(:final failure)) {
      return Failed(failure);
    }
    return _repository.sendMessage(draft);
  }
}
