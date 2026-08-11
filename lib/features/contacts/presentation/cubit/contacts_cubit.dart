import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/chat/domain/entities/conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/start_direct_conversation.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';
import 'package:hello_chat/features/contacts/domain/repositories/contact_repository.dart';
import 'package:hello_chat/features/contacts/presentation/cubit/contacts_state.dart';

class ContactsCubit extends Cubit<ContactsState> {
  ContactsCubit({
    required ContactRepository repository,
    required StartDirectConversation startDirectConversation,
  })  : _repository = repository,
        _startDirectConversation = startDirectConversation,
        super(const ContactsState());

  final ContactRepository _repository;
  final StartDirectConversation _startDirectConversation;

  StreamSubscription<Result<List<Contact>>>? _subscription;

  Future<void> load() async {
    await _subscription?.cancel();
    if (isClosed) return;

    emit(state.copyWith(status: ContactsStatus.loading, clearFailure: true));
    _subscription = _repository.watchContacts().listen(_onResult);
  }

  void _onResult(Result<List<Contact>> result) {
    if (isClosed) return;

    switch (result) {
      case Success(:final value):
        emit(state.copyWith(
          status: ContactsStatus.ready,
          source: value,
          visible: value.search(state.searchTerm),
          clearFailure: true,
        ));
      case Failed(:final failure):
        emit(state.copyWith(status: ContactsStatus.failure, failure: failure));
    }
  }

  /// Filters the address book already in memory — no I/O, so typing never
  /// produces a loading state.
  void search(String term) {
    emit(state.copyWith(
      searchTerm: term,
      visible: state.source.search(term),
    ));
  }

  /// Opens the thread with [contact], creating it if this is the first time.
  ///
  /// Returns the conversation so the caller can navigate to it. The cubit does
  /// not navigate itself — routing is the page's concern, not the state
  /// holder's.
  Future<Result<Conversation>> openConversationWith(Contact contact) =>
      _startDirectConversation(contactId: contact.id, title: contact.name);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
