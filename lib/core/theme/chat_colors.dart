import 'package:flutter/material.dart';

/// Colour roles that `ColorScheme` has no vocabulary for.
///
/// A message bubble is not a `surface`, a `primaryContainer`, or a `card` — it
/// is its own role that must be legible against the chat backdrop in both
/// brightnesses. Modelling these as a [ThemeExtension] keeps them themeable and
/// lerp-able, instead of scattering `Color(0xFFDCF8C6)` through widget files
/// where dark mode can never reach them.
@immutable
final class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.chatBackground,
    required this.outgoingBubble,
    required this.onOutgoingBubble,
    required this.incomingBubble,
    required this.onIncomingBubble,
    required this.bubbleMeta,
    required this.readReceipt,
    required this.dateChipBackground,
    required this.onDateChip,
    required this.presenceOnline,
    required this.archiveAction,
    required this.destructiveAction,
    required this.avatarPalette,
  });

  /// Backdrop behind the message list.
  final Color chatBackground;

  final Color outgoingBubble;
  final Color onOutgoingBubble;
  final Color incomingBubble;
  final Color onIncomingBubble;

  /// Timestamp and delivery-tick colour inside a bubble.
  final Color bubbleMeta;

  /// The "read" tick. Deliberately distinct from [bubbleMeta] because it is the
  /// one piece of bubble metadata that carries state.
  final Color readReceipt;

  final Color dateChipBackground;
  final Color onDateChip;

  final Color presenceOnline;

  final Color archiveAction;
  final Color destructiveAction;

  /// Deterministic avatar backgrounds, indexed by `AvatarIdentity.seed`.
  /// Tuned per brightness so initials stay legible on both.
  final List<Color> avatarPalette;

  Color avatarColor(int seed) => avatarPalette[seed % avatarPalette.length];

  @override
  ChatColors copyWith({
    Color? chatBackground,
    Color? outgoingBubble,
    Color? onOutgoingBubble,
    Color? incomingBubble,
    Color? onIncomingBubble,
    Color? bubbleMeta,
    Color? readReceipt,
    Color? dateChipBackground,
    Color? onDateChip,
    Color? presenceOnline,
    Color? archiveAction,
    Color? destructiveAction,
    List<Color>? avatarPalette,
  }) {
    return ChatColors(
      chatBackground: chatBackground ?? this.chatBackground,
      outgoingBubble: outgoingBubble ?? this.outgoingBubble,
      onOutgoingBubble: onOutgoingBubble ?? this.onOutgoingBubble,
      incomingBubble: incomingBubble ?? this.incomingBubble,
      onIncomingBubble: onIncomingBubble ?? this.onIncomingBubble,
      bubbleMeta: bubbleMeta ?? this.bubbleMeta,
      readReceipt: readReceipt ?? this.readReceipt,
      dateChipBackground: dateChipBackground ?? this.dateChipBackground,
      onDateChip: onDateChip ?? this.onDateChip,
      presenceOnline: presenceOnline ?? this.presenceOnline,
      archiveAction: archiveAction ?? this.archiveAction,
      destructiveAction: destructiveAction ?? this.destructiveAction,
      avatarPalette: avatarPalette ?? this.avatarPalette,
    );
  }

  @override
  ChatColors lerp(covariant ChatColors? other, double t) {
    if (other == null) return this;
    return ChatColors(
      chatBackground: Color.lerp(chatBackground, other.chatBackground, t)!,
      outgoingBubble: Color.lerp(outgoingBubble, other.outgoingBubble, t)!,
      onOutgoingBubble:
          Color.lerp(onOutgoingBubble, other.onOutgoingBubble, t)!,
      incomingBubble: Color.lerp(incomingBubble, other.incomingBubble, t)!,
      onIncomingBubble:
          Color.lerp(onIncomingBubble, other.onIncomingBubble, t)!,
      bubbleMeta: Color.lerp(bubbleMeta, other.bubbleMeta, t)!,
      readReceipt: Color.lerp(readReceipt, other.readReceipt, t)!,
      dateChipBackground:
          Color.lerp(dateChipBackground, other.dateChipBackground, t)!,
      onDateChip: Color.lerp(onDateChip, other.onDateChip, t)!,
      presenceOnline: Color.lerp(presenceOnline, other.presenceOnline, t)!,
      archiveAction: Color.lerp(archiveAction, other.archiveAction, t)!,
      destructiveAction:
          Color.lerp(destructiveAction, other.destructiveAction, t)!,
      avatarPalette: _lerpPalette(avatarPalette, other.avatarPalette, t),
    );
  }

  /// Palettes of differing length cannot be blended element-wise, so the
  /// destination wins outright rather than throwing mid-animation.
  static List<Color> _lerpPalette(List<Color> a, List<Color> b, double t) {
    if (a.length != b.length) return t < 0.5 ? a : b;
    return [
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ];
  }
}
