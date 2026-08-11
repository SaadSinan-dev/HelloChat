import 'package:equatable/equatable.dart';

/// A person in the user's address book.
final class Contact extends Equatable {
  const Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.isOnline = false,
    this.avatarUrl,
    this.lastSeenAt,
  });

  final String id;
  final String name;
  final String phoneNumber;
  final bool isOnline;
  final String? avatarUrl;

  /// Null when the contact has never been seen, or hides their presence.
  final DateTime? lastSeenAt;

  @override
  List<Object?> get props => [id, name, phoneNumber, isOnline, avatarUrl, lastSeenAt];
}

/// Search and ordering rules for the contact list.
extension ContactQuerying on List<Contact> {
  /// Matches [term] against name and phone number.
  ///
  /// Digits and separators are stripped from both sides of the phone
  /// comparison, so searching "963 20" finds a contact stored as "+963-20…".
  List<Contact> search(String term) {
    final needle = term.trim().toLowerCase();
    if (needle.isEmpty) return sortedByName();

    final digits = _digitsOnly(needle);

    return where((contact) {
      if (contact.name.toLowerCase().contains(needle)) return true;
      if (digits.isEmpty) return false;
      return _digitsOnly(contact.phoneNumber).contains(digits);
    }).toList()
      ..sort(_byName);
  }

  List<Contact> sortedByName() => [...this]..sort(_byName);

  static int _byName(Contact a, Contact b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  static String _digitsOnly(String value) =>
      value.replaceAll(RegExp('[^0-9]'), '');
}
