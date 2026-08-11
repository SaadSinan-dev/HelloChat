import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Loads one conversation's details.
///
/// The thread screen needs a title, presence and avatar before any message
/// arrives, and cannot assume it was reached from the list — a deep link opens
/// it with nothing but an id.
final class GetConversation {
  const GetConversation(this._repository);

  final ChatRepository _repository;

  Future<Result<Conversation>> call(String conversationId) =>
      _repository.getConversation(conversationId);
}
