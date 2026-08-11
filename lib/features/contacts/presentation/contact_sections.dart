import 'package:equatable/equatable.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';

/// A row in the contact list: an alphabetical heading, or a contact.
sealed class ContactListItem extends Equatable {
  const ContactListItem();
}

final class ContactSectionHeader extends ContactListItem {
  const ContactSectionHeader(this.letter);

  final String letter;

  @override
  List<Object?> get props => [letter];
}

final class ContactEntry extends ContactListItem {
  const ContactEntry(this.contact);

  final Contact contact;

  @override
  List<Object?> get props => [contact];
}

/// Flattens an alphabetically sorted list into headings plus entries.
///
/// A pure function over already-sorted input, so it walks the list once. The
/// previous implementation rebuilt a `Map<String, List<Contact>>` and then
/// re-sorted its keys inside `build`, on every frame.
List<ContactListItem> buildContactSections(List<Contact> contacts) {
  final items = <ContactListItem>[];
  String? currentLetter;

  for (final contact in contacts) {
    final letter = _sectionLetterFor(contact.name);
    if (letter != currentLetter) {
      items.add(ContactSectionHeader(letter));
      currentLetter = letter;
    }
    items.add(ContactEntry(contact));
  }

  return items;
}

/// First character of the name, or `#` for names that start with a symbol,
/// an emoji, or nothing at all.
String _sectionLetterFor(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '#';

  final first = String.fromCharCode(trimmed.runes.first);
  return RegExp(r'^[\p{L}\p{N}]', unicode: true).hasMatch(first)
      ? first.toUpperCase()
      : '#';
}
