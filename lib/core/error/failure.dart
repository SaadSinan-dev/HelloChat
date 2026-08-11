import 'package:equatable/equatable.dart';

/// A recoverable, expected error surfaced to the presentation layer.
///
/// Failures intentionally carry no user-facing text. Rendering a message is a
/// presentation concern: the same [NetworkFailure] must read differently in
/// English and Arabic, and differently again inside a snackbar versus a
/// full-screen error view. `FailureMessages` performs that mapping.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

/// The device or server could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The operation exceeded its time budget.
final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// Local storage could not be read or written.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// The requested resource does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// The caller lacks permission for the operation.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

/// User input did not satisfy a business rule.
final class ValidationFailure extends Failure {
  const ValidationFailure(this.issue);

  final ValidationIssue issue;

  @override
  List<Object?> get props => [issue];
}

/// Anything unanticipated. Always logged with its stack trace at the boundary
/// where it was caught, so an opaque UI message never means a lost diagnostic.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}

/// The specific rule that a piece of user input violated.
///
/// Sealed rather than an enum so an issue can carry the parameter needed to
/// describe it — `MessageTooLong` knows its own limit, which means the
/// presentation layer can render "limited to 4096 characters" without core
/// having to reach into a feature for the constant.
sealed class ValidationIssue extends Equatable {
  const ValidationIssue();

  @override
  List<Object?> get props => const [];
}

final class EmptyMessage extends ValidationIssue {
  const EmptyMessage();
}

final class MessageTooLong extends ValidationIssue {
  const MessageTooLong(this.limit);

  final int limit;

  @override
  List<Object?> get props => [limit];
}
