import 'package:hello_chat/features/contacts/data/models/contact_model.dart';

/// Source of the address book.
abstract interface class ContactLocalDataSource {
  Stream<List<ContactModel>> watchContacts();
}

/// Seeded, read-only address book.
///
/// Contacts are not editable in this build, so unlike the chat store there is
/// nothing to persist — the fixture is the whole dataset. It still flows
/// through `fromJson` so that swapping in a device-contacts or server source
/// later is a change to this class alone.
final class ContactLocalDataSourceImpl implements ContactLocalDataSource {
  ContactLocalDataSourceImpl({
    Duration readLatency = const Duration(milliseconds: 280),
    DateTime Function() clock = DateTime.now,
  })  : _readLatency = readLatency,
        _clock = clock;

  final Duration _readLatency;
  final DateTime Function() _clock;

  @override
  Stream<List<ContactModel>> watchContacts() async* {
    await Future<void>.delayed(_readLatency);
    yield [
      for (final json in _seed(_clock())) ContactModel.fromJson(json),
    ];
  }

  static List<Map<String, dynamic>> _seed(DateTime now) {
    const names = [
      'Ahmed Al-Hassan',
      'Aya Mustafa',
      'Bilal Younis',
      'Dina Ramzi',
      'Fatima Khalil',
      'Hana Saleh',
      'Khaled Samir',
      'Layla Kareem',
      'Lina Bassam',
      'Maya Faris',
      'Nour Al-Din',
      'Omar Nasser',
      'Rami Ziad',
      'Rania Fawzi',
      'Samer Hatem',
      'Sara Mahmoud',
      'Tarek Adel',
      'Wael Jaber',
      'Youssef Ibrahim',
      'Ziad Talal',
    ];

    return [
      for (var index = 0; index < names.length; index++)
        {
          'id': 'contact_$index',
          'name': names[index],
          // Padded so every number is the same length, which keeps the
          // digits-only search behaving predictably.
          'phoneNumber': '+963 9${(index + 10).toString().padLeft(2, '0')} '
              '${(100 + index * 7).toString().padLeft(3, '0')} 000',
          'isOnline': index % 4 == 0,
          'lastSeenAt':
              now.subtract(Duration(hours: index + 1)).toIso8601String(),
        },
    ];
  }
}
