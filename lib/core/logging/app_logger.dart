import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Severity ordering used to filter output.
enum LogLevel { debug, info, warning, error }

/// Application-wide logging contract.
///
/// An interface rather than direct `print` calls so that tests can assert on
/// diagnostics, and so a crash reporter can be attached later without touching
/// a single call site.
abstract interface class AppLogger {
  void debug(String message);

  void info(String message);

  void warning(String message, {Object? error, StackTrace? stackTrace});

  void error(String message, {Object? error, StackTrace? stackTrace});
}

/// Routes to `dart:developer`, which the Flutter tooling and DevTools consume.
///
/// `print` is deliberately avoided: it is synchronous, unstructured, stripped
/// inconsistently in release builds, and carries no severity.
final class DeveloperLogger implements AppLogger {
  const DeveloperLogger({LogLevel minimumLevel = LogLevel.debug})
      : _minimumLevel = minimumLevel;

  final LogLevel _minimumLevel;

  static const String _name = 'hello_chat';

  @override
  void debug(String message) => _log(LogLevel.debug, message);

  @override
  void info(String message) => _log(LogLevel.info, message);

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(LogLevel.warning, message, error: error, stackTrace: stackTrace);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(LogLevel.error, message, error: error, stackTrace: stackTrace);

  void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < _minimumLevel.index) return;

    // Release builds keep warnings and errors — those are the ones worth
    // forwarding to a crash reporter — but drop routine tracing.
    if (kReleaseMode && level.index < LogLevel.warning.index) return;

    developer.log(
      message,
      name: _name,
      level: _severity(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Maps to the `dart:developer` severity scale, which mirrors `package:logging`.
  int _severity(LogLevel level) => switch (level) {
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warning => 900,
        LogLevel.error => 1000,
      };
}
