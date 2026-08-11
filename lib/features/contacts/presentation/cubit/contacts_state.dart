import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';

enum ContactsStatus { initial, loading, ready, failure }

final class ContactsState extends Equatable {
  const ContactsState({
    this.status = ContactsStatus.initial,
    this.source = const [],
    this.visible = const [],
    this.searchTerm = '',
    this.failure,
  });

  final ContactsStatus status;

  /// The full address book, kept so searching filters in memory.
  final List<Contact> source;

  /// Search results, already sorted. Computed on change rather than in `build`.
  final List<Contact> visible;

  final String searchTerm;
  final Failure? failure;

  bool get isBusy =>
      status == ContactsStatus.initial || status == ContactsStatus.loading;

  bool get hasFailed => status == ContactsStatus.failure;

  bool get isEmpty => status == ContactsStatus.ready && visible.isEmpty;

  bool get isSearching => searchTerm.trim().isNotEmpty;

  ContactsState copyWith({
    ContactsStatus? status,
    List<Contact>? source,
    List<Contact>? visible,
    String? searchTerm,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ContactsState(
      status: status ?? this.status,
      source: source ?? this.source,
      visible: visible ?? this.visible,
      searchTerm: searchTerm ?? this.searchTerm,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, source, visible, searchTerm, failure];
}
