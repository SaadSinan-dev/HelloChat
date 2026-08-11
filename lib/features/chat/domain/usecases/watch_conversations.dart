import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Live, unfiltered conversation list.
///
/// Filtering is applied downstream by `applyQuery` rather than here, so that
/// changing the filter chip re-derives from the cached list instead of tearing
/// down and re-establishing the subscription on every tap.
final class WatchConversations {
  const WatchConversations(this._repository);

  final ChatRepository _repository;

  Stream<Result<List<Conversation>>> call() => _repository.watchConversations();
}
