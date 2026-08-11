import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Live message list for one conversation, oldest first.
final class WatchMessages {
  const WatchMessages(this._repository);

  final ChatRepository _repository;

  Stream<Result<List<Message>>> call(String conversationId) =>
      _repository.watchMessages(conversationId);
}
