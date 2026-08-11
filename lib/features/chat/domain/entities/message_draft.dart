import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/message.dart';

/// A message the user is composing, before it is accepted for sending.
///
/// Validation lives here rather than in the composer widget so the same rules
/// apply however a message is created — the send button, the keyboard's submit
/// action, or a future share intent — and so they can be tested without
/// pumping a widget.
final class MessageDraft extends Equatable {
  const MessageDraft({
    required this.conversationId,
    required this.rawBody,
    this.quotedMessage,
  });

  /// Chosen to match the practical ceiling of common messaging backends. Long
  /// enough that no real message hits it, short enough to stop a paste of an
  /// entire file.
  static const int maxLength = 4096;

  final String conversationId;
  final String rawBody;
  final Message? quotedMessage;

  /// Leading and trailing whitespace is never meaningful in a chat message.
  String get body => rawBody.trim();

  /// Whether the send affordance should be enabled.
  ///
  /// Cheaper than running [validate] on every keystroke, and it lets the UI
  /// prevent the empty case rather than reporting it after the fact.
  bool get isSendable => body.isNotEmpty && body.length <= maxLength;

  /// The authoritative check. Runs again at send time even though the UI
  /// disables the button, because a disabled button is a convenience, not a
  /// guarantee.
  Result<MessageDraft> validate() {
    if (body.isEmpty) {
      return const Failed(ValidationFailure(EmptyMessage()));
    }
    if (body.length > maxLength) {
      return const Failed(ValidationFailure(MessageTooLong(maxLength)));
    }
    return Success(this);
  }

  @override
  List<Object?> get props => [conversationId, rawBody, quotedMessage];
}
