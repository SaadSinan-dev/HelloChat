import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';

/// Read-only access to the address book.
///
/// No use-case layer sits on top of this one. The contract has a single member
/// and a single consumer, so a use case could only forward the call — the
/// least-privilege argument that justifies them in the chat feature does not
/// apply where there is nothing to withhold.
abstract interface class ContactRepository {
  Stream<Result<List<Contact>>> watchContacts();
}
