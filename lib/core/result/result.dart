import 'package:equatable/equatable.dart';
import 'package:hello_chat/core/error/failure.dart';

/// The outcome of an operation that is expected to fail some of the time.
///
/// Returning `Result<T>` instead of throwing makes the failure path part of the
/// signature, so the analyser — not a code reviewer — enforces that callers
/// handle it. Exhaustive `switch` over the sealed hierarchy means a new failure
/// mode cannot be silently ignored.
sealed class Result<T> extends Equatable {
  const Result();

  bool get isSuccess => this is Success<T>;

  /// The value on success, or `null`. Prefer [fold] or a `switch`; this exists
  /// for terse call sites where the failure genuinely does not matter.
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failed<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Failed<T>(:final failure) => failure,
      };

  /// Collapses both branches into a single value.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) =>
      switch (this) {
        Success<T>(:final value) => onSuccess(value),
        Failed<T>(:final failure) => onFailure(failure),
      };

  /// Transforms the success value, propagating any failure untouched.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Success<T>(:final value) => Success(transform(value)),
        Failed<T>(:final failure) => Failed(failure),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
