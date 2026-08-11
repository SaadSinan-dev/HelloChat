import 'package:equatable/equatable.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// A chat thread as it appears in the conversation list.
///
/// [lastMessage] is embedded rather than fetched separately: the list needs a
/// preview for every row, and a per-row lookup would turn one read into N.
final class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.lastMessage,
    this.unreadCount = 0,
    this.isGroup = false,
    this.isOnline = false,
    this.isMuted = false,
    this.isPinned = false,
    this.isArchived = false,
    this.avatarUrl,
  });

  final String id;
  final String title;

  /// Sort key. Held separately from `lastMessage.sentAt` so a conversation with
  /// no messages still has a defined position instead of sinking to the bottom.
  final DateTime updatedAt;

  final Message? lastMessage;
  final int unreadCount;
  final bool isGroup;
  final bool isOnline;
  final bool isMuted;
  final bool isPinned;
  final bool isArchived;
  final String? avatarUrl;

  bool get hasUnread => unreadCount > 0;

  /// Presence is a person-level concept; a group is never "online".
  bool get showsPresence => isOnline && !isGroup;

  Conversation copyWith({
    String? title,
    DateTime? updatedAt,
    Message? lastMessage,
    int? unreadCount,
    bool? isOnline,
    bool? isMuted,
    bool? isPinned,
    bool? isArchived,
  }) {
    return Conversation(
      id: id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup: isGroup,
      isOnline: isOnline ?? this.isOnline,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      avatarUrl: avatarUrl,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        updatedAt,
        lastMessage,
        unreadCount,
        isGroup,
        isOnline,
        isMuted,
        isPinned,
        isArchived,
        avatarUrl,
      ];
}
