import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';
import 'package:hello_chat/features/chat/domain/entities/message_draft.dart';

/// Everything the chat feature needs from storage, expressed without naming a
/// storage technology.
///
/// The domain owns this contract; the data layer implements it. That inversion
/// is what lets the current in-memory source be swapped for a REST or realtime
/// backend without a single change above this file.
///
/// Reads are [Stream]s because a conversation list is live data: sending a
/// message must update the thread and the list that contains it, without either
/// screen polling the other. Writes are [Future]s because they complete once.
abstract interface class ChatRepository {
  /// All non-archived and archived conversations, unordered.
  ///
  /// Ordering and filtering are applied by the domain's `applyQuery`, not here,
  /// so the same stream can back several differently-sorted views.
  Stream<Result<List<Conversation>>> watchConversations();

  /// Messages in [conversationId], oldest first.
  Stream<Result<List<Message>>> watchMessages(String conversationId);

  /// A single conversation, for screens entered by deep link that have no
  /// list entry to carry the header details.
  Future<Result<Conversation>> getConversation(String conversationId);

  /// Opens the one-to-one conversation with a contact, creating it on first
  /// use.
  ///
  /// Idempotent: calling it twice for the same contact returns the same
  /// conversation rather than accumulating duplicate threads.
  Future<Result<Conversation>> startDirectConversation({
    required String contactId,
    required String title,
  });

  /// Appends [draft] to its conversation and returns the stored message.
  Future<Result<Message>> sendMessage(MessageDraft draft);

  /// Soft-deletes a message, leaving a tombstone in place.
  Future<Result<void>> deleteMessage({
    required String conversationId,
    required String messageId,
  });

  Future<Result<void>> markConversationAsRead(String conversationId);

  Future<Result<void>> setConversationPinned(
    String conversationId, {
    required bool isPinned,
  });

  Future<Result<void>> setConversationMuted(
    String conversationId, {
    required bool isMuted,
  });

  Future<Result<void>> setConversationArchived(
    String conversationId, {
    required bool isArchived,
  });

  Future<Result<void>> deleteConversation(String conversationId);
}
