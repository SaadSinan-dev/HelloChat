import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';

enum CallsStatus { initial, loading, ready, failure }

final class CallsState extends Equatable {
  const CallsState({
    this.status = CallsStatus.initial,
    this.source = const [],
    this.visible = const [],
    this.filter = CallFilter.all,
    this.failure,
  });

  final CallsStatus status;
  final List<CallLogEntry> source;
  final List<CallLogEntry> visible;
  final CallFilter filter;
  final Failure? failure;

  bool get isBusy =>
      status == CallsStatus.initial || status == CallsStatus.loading;

  bool get hasFailed => status == CallsStatus.failure;

  bool get isEmpty => status == CallsStatus.ready && visible.isEmpty;

  CallsState copyWith({
    CallsStatus? status,
    List<CallLogEntry>? source,
    List<CallLogEntry>? visible,
    CallFilter? filter,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return CallsState(
      status: status ?? this.status,
      source: source ?? this.source,
      visible: visible ?? this.visible,
      filter: filter ?? this.filter,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, source, visible, filter, failure];
}
