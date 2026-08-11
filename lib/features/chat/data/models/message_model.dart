import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// Storage representation of a [Message].
///
/// Kept separate from the entity so that serialisation concerns — ISO-8601
/// dates, enum names as strings, snake-free JSON keys — stay out of the domain.
/// The entity can then change shape for business reasons without breaking data
/// already written to disk, and vice versa.
final class MessageModel {
  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.body,
    required this.sentAt,
    required this.isOutgoing,
    required this.status,
    this.senderName,
    this.quotedMessageId,
    this.quotedPreview,
    this.isDeleted = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    try {
      return MessageModel(
        id: json['id']! as String,
        conversationId: json['conversationId']! as String,
        body: json['body']! as String,
        sentAt: DateTime.parse(json['sentAt']! as String),
        isOutgoing: json['isOutgoing']! as bool,
        status: _statusFromName(json['status'] as String?),
        senderName: json['senderName'] as String?,
        quotedMessageId: json['quotedMessageId'] as String?,
        quotedPreview: json['quotedPreview'] as String?,
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
    } on Object catch (error, stackTrace) {
      // A malformed record is a storage fault, not a programming error at the
      // call site — surface it as one so the repository can translate it.
      throw CacheException(cause: error, stackTrace: stackTrace);
    }
  }

  factory MessageModel.fromEntity(Message message) => MessageModel(
        id: message.id,
        conversationId: message.conversationId,
        body: message.body,
        sentAt: message.sentAt,
        isOutgoing: message.isOutgoing,
        status: message.status,
        senderName: message.senderName,
        quotedMessageId: message.quotedMessageId,
        quotedPreview: message.quotedPreview,
        isDeleted: message.isDeleted,
      );

  final String id;
  final String conversationId;
  final String body;
  final DateTime sentAt;
  final bool isOutgoing;
  final MessageDeliveryStatus status;
  final String? senderName;
  final String? quotedMessageId;
  final String? quotedPreview;
  final bool isDeleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'body': body,
        'sentAt': sentAt.toIso8601String(),
        'isOutgoing': isOutgoing,
        'status': status.name,
        if (senderName != null) 'senderName': senderName,
        if (quotedMessageId != null) 'quotedMessageId': quotedMessageId,
        if (quotedPreview != null) 'quotedPreview': quotedPreview,
        'isDeleted': isDeleted,
      };

  Message toEntity() => Message(
        id: id,
        conversationId: conversationId,
        body: body,
        sentAt: sentAt,
        isOutgoing: isOutgoing,
        status: status,
        senderName: senderName,
        quotedMessageId: quotedMessageId,
        quotedPreview: quotedPreview,
        isDeleted: isDeleted,
      );

  MessageModel copyWith({
    MessageDeliveryStatus? status,
    bool? isDeleted,
    String? body,
  }) =>
      MessageModel(
        id: id,
        conversationId: conversationId,
        body: body ?? this.body,
        sentAt: sentAt,
        isOutgoing: isOutgoing,
        status: status ?? this.status,
        senderName: senderName,
        quotedMessageId: quotedMessageId,
        quotedPreview: quotedPreview,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  /// Unknown or missing values fall back to `sent` rather than throwing: a
  /// status added by a newer build should not make old records unreadable.
  static MessageDeliveryStatus _statusFromName(String? name) {
    return MessageDeliveryStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => MessageDeliveryStatus.sent,
    );
  }
}
