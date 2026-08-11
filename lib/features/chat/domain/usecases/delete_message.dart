import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Soft-deletes a message.
///
/// The message is kept as a tombstone rather than removed, so the surrounding
/// thread keeps its shape and quotes pointing at it still resolve.
final class DeleteMessage {
  const DeleteMessage(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call({
    required String conversationId,
    required String messageId,
  }) =>
      _repository.deleteMessage(
        conversationId: conversationId,
        messageId: messageId,
      );
}
