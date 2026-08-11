import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';

/// Turns a typed [Failure] into localised copy.
///
/// This is the only place failures acquire words. Keeping it here — rather than
/// storing a `message` string on the failure itself — means the same failure
/// renders in English or Arabic depending on the reader, and that a translator
/// never has to open Dart source to change wording.
extension FailureL10n on Failure {
  /// Short headline for a full-screen or inline error state.
  String title(AppLocalizations l10n) => switch (this) {
        NetworkFailure() => l10n.errorNetworkTitle,
        TimeoutFailure() => l10n.errorTimeoutTitle,
        CacheFailure() => l10n.errorCacheTitle,
        NotFoundFailure() => l10n.errorNotFoundTitle,
        UnauthorizedFailure() => l10n.errorUnauthorizedTitle,
        ValidationFailure() || UnexpectedFailure() => l10n.errorUnexpectedTitle,
      };

  /// Explanatory line beneath [title], and the text used on its own in a
  /// snackbar.
  String body(AppLocalizations l10n) => switch (this) {
        NetworkFailure() => l10n.errorNetworkBody,
        TimeoutFailure() => l10n.errorTimeoutBody,
        CacheFailure() => l10n.errorCacheBody,
        NotFoundFailure() => l10n.errorNotFoundBody,
        UnauthorizedFailure() => l10n.errorUnauthorizedBody,
        ValidationFailure(:final issue) => issue.message(l10n),
        UnexpectedFailure() => l10n.errorUnexpectedBody,
      };

  /// Whether offering a retry button makes sense. Retrying a validation error
  /// or a missing resource just repeats the same outcome.
  bool get isRetryable => switch (this) {
        NetworkFailure() || TimeoutFailure() || UnexpectedFailure() => true,
        CacheFailure() ||
        NotFoundFailure() ||
        UnauthorizedFailure() ||
        ValidationFailure() =>
          false,
      };
}

extension ValidationIssueL10n on ValidationIssue {
  String message(AppLocalizations l10n) => switch (this) {
        EmptyMessage() => l10n.validationEmptyMessage,
        MessageTooLong(:final limit) => l10n.validationMessageTooLong(limit),
      };
}
