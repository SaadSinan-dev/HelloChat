import 'package:hello_chat/features/chat/data/models/conversation_model.dart';
import 'package:hello_chat/features/chat/data/models/message_model.dart';

/// A conversation together with its most recent message.
///
/// The store keeps conversations and messages in separate collections, but
/// every list row needs both. Emitting them pre-joined keeps the read at one
/// pass instead of one lookup per row, and keeps the repository from having to
/// know how the store is partitioned.
final class ConversationSnapshot {
  const ConversationSnapshot({required this.conversation, this.lastMessage});

  final ConversationModel conversation;

  /// Null for a conversation with no messages, or one whose only messages have
  /// been deleted.
  final MessageModel? lastMessage;
}
