import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Single-conversation state changes.
///
/// Grouped in one file because they are variations on one intent — "change a
/// flag on this conversation" — and splitting five twelve-line classes across
/// five files would obscure that rather than reveal it.
///
/// They exist as separate types, rather than the cubits holding the whole
/// [ChatRepository], so each cubit is injected with exactly the capabilities it
/// needs. The thread screen cannot reach `deleteConversation` because it is
/// never handed it.
final class MarkConversationAsRead {
  const MarkConversationAsRead(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call(String conversationId) =>
      _repository.markConversationAsRead(conversationId);
}

final class SetConversationPinned {
  const SetConversationPinned(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call(String conversationId, {required bool isPinned}) =>
      _repository.setConversationPinned(conversationId, isPinned: isPinned);
}

final class SetConversationMuted {
  const SetConversationMuted(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call(String conversationId, {required bool isMuted}) =>
      _repository.setConversationMuted(conversationId, isMuted: isMuted);
}

final class SetConversationArchived {
  const SetConversationArchived(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call(
    String conversationId, {
    required bool isArchived,
  }) =>
      _repository.setConversationArchived(conversationId, isArchived: isArchived);
}

final class DeleteConversation {
  const DeleteConversation(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call(String conversationId) =>
      _repository.deleteConversation(conversationId);
}
