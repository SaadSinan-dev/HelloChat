import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// Builders with sensible defaults, so each test names only the fields it is
/// actually asserting on. Without these, a test about sort order ends up
/// stating a title, an avatar and an unread count that have nothing to do with
/// what it is checking.
Conversation conversation({
  String id = 'c1',
  String title = 'Conversation',
  DateTime? updatedAt,
  Message? lastMessage,
  int unreadCount = 0,
  bool isGroup = false,
  bool isOnline = false,
  bool isMuted = false,
  bool isPinned = false,
  bool isArchived = false,
}) {
  return Conversation(
    id: id,
    title: title,
    updatedAt: updatedAt ?? DateTime(2026, 8, 10, 12),
    lastMessage: lastMessage,
    unreadCount: unreadCount,
    isGroup: isGroup,
    isOnline: isOnline,
    isMuted: isMuted,
    isPinned: isPinned,
    isArchived: isArchived,
  );
}

Message message({
  String id = 'm1',
  String conversationId = 'c1',
  String body = 'Hello',
  DateTime? sentAt,
  bool isOutgoing = false,
  MessageDeliveryStatus status = MessageDeliveryStatus.sent,
  String? senderName,
  String? quotedMessageId,
  String? quotedPreview,
  bool isDeleted = false,
}) {
  return Message(
    id: id,
    conversationId: conversationId,
    body: body,
    sentAt: sentAt ?? DateTime(2026, 8, 10, 12),
    isOutgoing: isOutgoing,
    status: status,
    senderName: senderName,
    quotedMessageId: quotedMessageId,
    quotedPreview: quotedPreview,
    isDeleted: isDeleted,
  );
}
