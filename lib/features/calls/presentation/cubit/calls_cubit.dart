import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';
import 'package:hello_chat/features/calls/domain/repositories/call_repository.dart';
import 'package:hello_chat/features/calls/presentation/cubit/calls_state.dart';

class CallsCubit extends Cubit<CallsState> {
  CallsCubit({required CallRepository repository})
      : _repository = repository,
        super(const CallsState());

  final CallRepository _repository;

  StreamSubscription<Result<List<CallLogEntry>>>? _subscription;

  Future<void> load() async {
    await _subscription?.cancel();
    if (isClosed) return;

    emit(state.copyWith(status: CallsStatus.loading, clearFailure: true));
    _subscription = _repository.watchCalls().listen(_onResult);
  }

  void _onResult(Result<List<CallLogEntry>> result) {
    if (isClosed) return;

    switch (result) {
      case Success(:final value):
        emit(state.copyWith(
          status: CallsStatus.ready,
          source: value,
          visible: value.applyFilter(state.filter),
          clearFailure: true,
        ));
      case Failed(:final failure):
        emit(state.copyWith(status: CallsStatus.failure, failure: failure));
    }
  }

  /// Re-derives from the list already in memory, so switching tabs is instant.
  void filterBy(CallFilter filter) {
    emit(state.copyWith(
      filter: filter,
      visible: state.source.applyFilter(filter),
    ));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
