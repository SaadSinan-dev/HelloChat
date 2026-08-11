import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/utils/avatar_identity.dart';

void main() {
  group('initials', () {
    test('uses the first and last word of a full name', () {
      expect(AvatarIdentity.forName('Ahmed Al-Hassan').initials, 'AA');
    });

    test('uses a single letter for a mononym', () {
      expect(AvatarIdentity.forName('Layla').initials, 'L');
    });

    test('skips words that do not start with a letter or digit', () {
      // The emoji must not become an initial.
      expect(AvatarIdentity.forName('Family 🏠').initials, 'F');
      expect(AvatarIdentity.forName('Dev Community 👨‍💻').initials, 'DC');
    });

    test('uppercases the result', () {
      expect(AvatarIdentity.forName('omar nasser').initials, 'ON');
    });

    test('collapses repeated whitespace', () {
      expect(AvatarIdentity.forName('  Omar   Nasser  ').initials, 'ON');
    });

    test('falls back for an empty name instead of throwing', () {
      // The previous implementation indexed `name[0]` and crashed here.
      expect(AvatarIdentity.forName('').initials, '#');
      expect(AvatarIdentity.forName('   ').initials, '#');
    });

    test('falls back for a name with no letters or digits', () {
      expect(AvatarIdentity.forName('🎉 ✨').initials, '#');
    });

    test('handles Arabic names', () {
      expect(AvatarIdentity.forName('أحمد الحسن').initials, 'أا');
    });
  });

  group('seed', () {
    test('is stable for the same name', () {
      expect(
        AvatarIdentity.forName('Omar Nasser').seed,
        AvatarIdentity.forName('Omar Nasser').seed,
      );
    });

    test('ignores surrounding whitespace', () {
      expect(
        AvatarIdentity.forName('  Omar Nasser  ').seed,
        AvatarIdentity.forName('Omar Nasser').seed,
      );
    });

    test('is always non-negative, so it is safe as a modulo index', () {
      final names = [
        '',
        'a',
        'Ahmed Al-Hassan',
        'ZZZZZZZZZZZZZZZZZZZZZZZZ',
        'أحمد',
        'Dev Community 👨‍💻',
      ];

      for (final name in names) {
        expect(AvatarIdentity.forName(name).seed, greaterThanOrEqualTo(0));
      }
    });

    test('differs for names sharing a first letter', () {
      // The old implementation keyed off `codeUnits.first`, so every one of
      // these collided into the same avatar colour.
      final seeds = ['Ahmed', 'Aya', 'Adam', 'Amal']
          .map((name) => AvatarIdentity.forName(name).seed % 8)
          .toSet();

      expect(seeds.length, greaterThan(1));
    });
  });

  test('value equality is by content', () {
    expect(
      AvatarIdentity.forName('Omar'),
      AvatarIdentity.forName('Omar'),
    );
  });
}
