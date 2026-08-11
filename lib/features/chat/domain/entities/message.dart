import 'package:equatable/equatable.dart';

/// How far an outgoing message has travelled.
///
/// Only meaningful for outgoing messages; the UI never renders it for
/// incoming ones.
enum MessageDeliveryStatus { sent, delivered, read }

/// A single message within a conversation.
///
/// Immutable. The previous implementation mutated `status` and `isDeleted` in
/// place, which meant a list could change without its identity changing — so
/// `AnimatedList`, `Equatable`-driven rebuilds and any future caching layer all
/// silently saw stale data.
final class Message extends Equatable {
  const Message({
    required this.id,
    required this.conversationId,
    required this.body,
    required this.sentAt,
    required this.isOutgoing,
    this.status = MessageDeliveryStatus.sent,
    this.senderName,
    this.quotedMessageId,
    this.quotedPreview,
    this.isDeleted = false,
  });

  final String id;
  final String conversationId;

  /// Empty when [isDeleted]; the UI substitutes a localised tombstone rather
  /// than storing that sentence as content.
  final String body;

  final DateTime sentAt;
  final bool isOutgoing;
  final MessageDeliveryStatus status;

  /// Display name of the sender. Only populated for group conversations, where
  /// "who said this" is not implied by the bubble alignment.
  final String? senderName;

  final String? quotedMessageId;

  /// Snapshot of the quoted message's text, captured at send time.
  ///
  /// Denormalised deliberately: a quote must keep showing what was actually
  /// replied to even after the original is edited or deleted.
  final String? quotedPreview;

  final bool isDeleted;

  bool get isQuoting => quotedMessageId != null;

  Message copyWith({
    MessageDeliveryStatus? status,
    bool? isDeleted,
    String? body,
  }) {
    return Message(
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
  }

  @override
  List<Object?> get props => [
        id,
        conversationId,
        body,
        sentAt,
        isOutgoing,
        status,
        senderName,
        quotedMessageId,
        quotedPreview,
        isDeleted,
      ];
}
