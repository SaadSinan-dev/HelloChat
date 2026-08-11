import 'package:equatable/equatable.dart';

/// Deterministic initials and colour seed derived from a display name.
///
/// This replaces four near-identical copies of the same logic that previously
/// lived inside widget files. Two of them indexed `name[0]` and
/// `name.codeUnits.first` directly, which threw on an empty name and gave every
/// name sharing a first letter the same colour.
final class AvatarIdentity extends Equatable {
  const AvatarIdentity._({required this.initials, required this.seed});

  /// Derives an identity from [name]. Total: any string, including empty ones
  /// and ones that begin with an emoji, produces a usable result.
  factory AvatarIdentity.forName(String name) {
    final words = name
        .trim()
        .split(_whitespace)
        .where((word) => word.isNotEmpty && _startsWithLetterOrDigit(word))
        .toList(growable: false);

    final initials = switch (words.length) {
      0 => _fallbackInitial,
      1 => _firstCharacter(words.first),
      _ => '${_firstCharacter(words.first)}${_firstCharacter(words.last)}',
    };

    return AvatarIdentity._(
      initials: initials.toUpperCase(),
      seed: _stableSeed(name.trim()),
    );
  }

  /// One or two characters suitable for display inside an avatar.
  final String initials;

  /// Non-negative, stable across runs. Callers pick a colour with
  /// `palette[seed % palette.length]`.
  ///
  /// Derived from every character rather than only the first, so `Ahmed` and
  /// `Aya` no longer collide.
  final int seed;

  static const String _fallbackInitial = '#';
  static final RegExp _whitespace = RegExp(r'\s+');
  static final RegExp _letterOrDigit = RegExp(r'^[\p{L}\p{N}]', unicode: true);

  static bool _startsWithLetterOrDigit(String word) =>
      _letterOrDigit.hasMatch(word);

  static String _firstCharacter(String word) =>
      String.fromCharCode(word.runes.first);

  /// FNV-1a, truncated to 31 bits so the result is always non-negative and
  /// identical on 32- and 64-bit platforms as well as on the web.
  static int _stableSeed(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = (hash ^ unit) * 0x01000193;
      hash &= 0x7fffffff;
    }
    return hash;
  }

  @override
  List<Object?> get props => [initials, seed];
}
