import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';

/// Opens the conversation with a contact, creating it the first time.
///
/// This is the seam the contacts feature reaches through. Exposing a single use
/// case rather than the whole [ChatRepository] keeps that cross-feature
/// dependency to exactly one verb.
final class StartDirectConversation {
  const StartDirectConversation(this._repository);

  final ChatRepository _repository;

  Future<Result<Conversation>> call({
    required String contactId,
    required String title,
  }) =>
      _repository.startDirectConversation(
        contactId: contactId,
        title: title,
      );
}
