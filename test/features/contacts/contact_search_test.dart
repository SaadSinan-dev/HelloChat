import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';
import 'package:hello_chat/features/contacts/presentation/contact_sections.dart';

void main() {
  Contact contact({
    required String id,
    required String name,
    String phoneNumber = '+963 910 100 000',
  }) =>
      Contact(id: id, name: name, phoneNumber: phoneNumber);

  final directory = [
    contact(id: '1', name: 'Omar Nasser', phoneNumber: '+963 911 222 333'),
    contact(id: '2', name: 'Layla Kareem', phoneNumber: '+963 944 555 666'),
    contact(id: '3', name: 'ahmed al-hassan', phoneNumber: '+963 977 888 999'),
  ];

  group('search', () {
    test('returns everything sorted by name for an empty term', () {
      final result = directory.search('');

      expect(result.map((c) => c.id), ['3', '2', '1']);
    });

    test('sorts case-insensitively', () {
      // Lowercase "ahmed" must sort before "Layla", not after every capital.
      expect(directory.search('').first.name, 'ahmed al-hassan');
    });

    test('matches a name fragment case-insensitively', () {
      expect(directory.search('LAY').map((c) => c.id), ['2']);
    });

    test('matches a phone number ignoring separators', () {
      // Stored as "+963 911 222 333"; typed without spaces.
      expect(directory.search('911222').map((c) => c.id), ['1']);
    });

    test('matches a phone number typed with its own separators', () {
      expect(directory.search('944-555').map((c) => c.id), ['2']);
    });

    test('returns nothing when there is no match', () {
      expect(directory.search('zzz'), isEmpty);
    });

    test('ignores surrounding whitespace', () {
      expect(directory.search('  omar  ').map((c) => c.id), ['1']);
    });

    test('does not mutate the source list', () {
      final source = [...directory];
      source.search('omar');

      expect(source.map((c) => c.id), ['1', '2', '3']);
    });
  });

  group('buildContactSections', () {
    test('emits one header per starting letter', () {
      final items = buildContactSections([
        contact(id: '1', name: 'Adam'),
        contact(id: '2', name: 'Amal'),
        contact(id: '3', name: 'Basma'),
      ]);

      final headers =
          items.whereType<ContactSectionHeader>().map((h) => h.letter);
      expect(headers, ['A', 'B']);
    });

    test('uppercases the header letter', () {
      final items = buildContactSections([contact(id: '1', name: 'adam')]);

      expect(
        items.whereType<ContactSectionHeader>().single.letter,
        'A',
      );
    });

    test('files names that do not start with a letter under #', () {
      final items = buildContactSections([
        contact(id: '1', name: '🎉 Party Group'),
        contact(id: '2', name: ''),
      ]);

      expect(
        items.whereType<ContactSectionHeader>().map((h) => h.letter),
        ['#'],
      );
    });

    test('keeps every contact, in order', () {
      final items = buildContactSections([
        contact(id: '1', name: 'Adam'),
        contact(id: '2', name: 'Basma'),
      ]);

      expect(
        items.whereType<ContactEntry>().map((e) => e.contact.id),
        ['1', '2'],
      );
    });

    test('returns nothing for an empty directory', () {
      expect(buildContactSections([]), isEmpty);
    });
  });
}
