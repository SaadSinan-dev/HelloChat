import 'package:hello_chat/core/error/failure.dart';

/// A fault raised by the data layer.
///
/// Data sources throw these; repositories translate them into [Failure]s.
/// The split keeps `throw`/`catch` — which is the natural idiom for I/O — from
/// leaking past the repository boundary, where the domain expects a value.
sealed class AppException implements Exception {
  const AppException({this.cause, this.stackTrace});

  /// The originating error, retained for logging rather than for display.
  final Object? cause;
  final StackTrace? stackTrace;

  /// The domain-level failure this exception corresponds to.
  Failure toFailure();

  @override
  String toString() => '$runtimeType(cause: $cause)';
}

final class NetworkException extends AppException {
  const NetworkException({super.cause, super.stackTrace});

  @override
  Failure toFailure() => const NetworkFailure();
}

/// Named to avoid colliding with `dart:async`'s `TimeoutException`.
final class RequestTimeoutException extends AppException {
  const RequestTimeoutException({super.cause, super.stackTrace});

  @override
  Failure toFailure() => const TimeoutFailure();
}

final class CacheException extends AppException {
  const CacheException({super.cause, super.stackTrace});

  @override
  Failure toFailure() => const CacheFailure();
}

final class NotFoundException extends AppException {
  const NotFoundException({super.cause, super.stackTrace});

  @override
  Failure toFailure() => const NotFoundFailure();
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException({super.cause, super.stackTrace});

  @override
  Failure toFailure() => const UnauthorizedFailure();
}
