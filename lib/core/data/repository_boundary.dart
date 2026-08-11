import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/result/result.dart';

/// The single translation point between thrown data-layer faults and the
/// [Result] values the domain consumes.
///
/// Mixed into repository implementations so the try/catch is written once
/// rather than in every method, and so no unexpected error can reach the UI
/// without first being logged with its stack trace.
mixin RepositoryBoundary {
  AppLogger get logger;

  /// Runs [operation], converting any fault into a [Failed] result.
  ///
  /// [description] names the operation in log output — it is a diagnostic, not
  /// a user-facing string.
  Future<Result<T>> guard<T>(
    Future<T> Function() operation, {
    required String description,
  }) async {
    try {
      return Success(await operation());
    } on AppException catch (exception) {
      logger.warning(
        '$description failed',
        error: exception,
        stackTrace: exception.stackTrace,
      );
      return Failed(exception.toFailure());
    } catch (error, stackTrace) {
      logger.error(
        '$description failed unexpectedly',
        error: error,
        stackTrace: stackTrace,
      );
      return const Failed(UnexpectedFailure());
    }
  }

  /// The streaming counterpart to [guard].
  ///
  /// A failing stream emits its [Failed] value and then completes, rather than
  /// staying open: the source is gone, so the only thing that can recover is
  /// the UI's retry, which resubscribes.
  Stream<Result<T>> guardStream<T>(
    Stream<T> source, {
    required String description,
  }) async* {
    try {
      // `await for`, not `yield*`. A `yield*` forwards the source's errors
      // straight to the output stream, bypassing this try/catch entirely — the
      // failure would surface as an unhandled stream error in the UI instead of
      // a `Failed` value. Only `await for` routes errors through the handler.
      await for (final value in source) {
        yield Success(value);
      }
    } on AppException catch (exception) {
      logger.warning(
        '$description failed',
        error: exception,
        stackTrace: exception.stackTrace,
      );
      yield Failed(exception.toFailure());
    } on Object catch (error, stackTrace) {
      logger.error(
        '$description failed unexpectedly',
        error: error,
        stackTrace: stackTrace,
      );
      yield const Failed(UnexpectedFailure());
    }
  }
}
