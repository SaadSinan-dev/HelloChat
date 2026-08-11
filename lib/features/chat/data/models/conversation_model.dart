import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// Storage representation of a [Conversation].
///
/// Note what is absent: the last message. The entity carries one because every
/// list row needs a preview, but storing it here too would mean the same text
/// lived in two places and could disagree. The repository joins it on read.
final class ConversationModel {
  const ConversationModel({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.unreadCount = 0,
    this.isGroup = false,
    this.isOnline = false,
    this.isMuted = false,
    this.isPinned = false,
    this.isArchived = false,
    this.avatarUrl,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    try {
      return ConversationModel(
        id: json['id']! as String,
        title: json['title']! as String,
        updatedAt: DateTime.parse(json['updatedAt']! as String),
        unreadCount: json['unreadCount'] as int? ?? 0,
        isGroup: json['isGroup'] as bool? ?? false,
        isOnline: json['isOnline'] as bool? ?? false,
        isMuted: json['isMuted'] as bool? ?? false,
        isPinned: json['isPinned'] as bool? ?? false,
        isArchived: json['isArchived'] as bool? ?? false,
        avatarUrl: json['avatarUrl'] as String?,
      );
    } on Object catch (error, stackTrace) {
      throw CacheException(cause: error, stackTrace: stackTrace);
    }
  }

  final String id;
  final String title;
  final DateTime updatedAt;
  final int unreadCount;
  final bool isGroup;
  final bool isOnline;
  final bool isMuted;
  final bool isPinned;
  final bool isArchived;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'unreadCount': unreadCount,
        'isGroup': isGroup,
        'isOnline': isOnline,
        'isMuted': isMuted,
        'isPinned': isPinned,
        'isArchived': isArchived,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      };

  /// [lastMessage] is supplied by the repository from the message store.
  Conversation toEntity({Message? lastMessage}) => Conversation(
        id: id,
        title: title,
        updatedAt: updatedAt,
        lastMessage: lastMessage,
        unreadCount: unreadCount,
        isGroup: isGroup,
        isOnline: isOnline,
        isMuted: isMuted,
        isPinned: isPinned,
        isArchived: isArchived,
        avatarUrl: avatarUrl,
      );

  ConversationModel copyWith({
    DateTime? updatedAt,
    int? unreadCount,
    bool? isMuted,
    bool? isPinned,
    bool? isArchived,
  }) =>
      ConversationModel(
        id: id,
        title: title,
        updatedAt: updatedAt ?? this.updatedAt,
        unreadCount: unreadCount ?? this.unreadCount,
        isGroup: isGroup,
        isOnline: isOnline,
        isMuted: isMuted ?? this.isMuted,
        isPinned: isPinned ?? this.isPinned,
        isArchived: isArchived ?? this.isArchived,
        avatarUrl: avatarUrl,
      );
}
