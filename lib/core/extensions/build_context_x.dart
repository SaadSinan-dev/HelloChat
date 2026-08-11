import 'package:flutter/material.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/l10n/failure_l10n.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/theme/chat_colors.dart';

/// Shorthands for the inherited lookups that appear in nearly every `build`.
///
/// `context.l10n.navChats` reads better than
/// `AppLocalizations.of(context).navChats`, and the terseness is what makes
/// localising every string tolerable rather than a chore people skip.
extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Chat-specific colour roles. Non-null by construction: [AppTheme] registers
  /// the extension on both themes, so a null here is a wiring bug worth
  /// failing loudly on rather than silently painting the wrong colours.
  ChatColors get chatColors {
    final colors = Theme.of(this).extension<ChatColors>();
    assert(
      colors != null,
      'ChatColors is missing from the active theme. Build themes with '
      'AppTheme.light() / AppTheme.dark(), which register it.',
    );
    return colors!;
  }

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  /// Layout width available to the app, used to pick between the bottom
  /// navigation bar and the navigation rail.
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isCompact => AppBreakpoints.isCompact(screenWidth);
}

/// Transient feedback, addressed to the messenger rather than to a context.
///
/// This is the form that survives an `await`. A row in a list is disposed the
/// moment the action it triggered removes it from that list, so reporting the
/// outcome through the row's own `BuildContext` silently drops the message —
/// including its Undo. Capturing the messenger *before* awaiting is the only
/// reliable way to report on an action that destroys its own trigger.
extension ScaffoldMessengerMessaging on ScaffoldMessengerState {
  /// Replaces any visible snackbar rather than queueing behind it, so rapid
  /// actions show the newest outcome instead of a backlog of stale ones.
  void showMessage(String message, {SnackBarAction? action}) {
    this
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  /// Surfaces a failure that should interrupt but not replace the screen — a
  /// pin that did not stick, rather than a list that would not load.
  void showFailure(Failure failure, AppLocalizations l10n) =>
      showMessage(failure.body(l10n));
}

/// Convenience for the synchronous case, where the context is known to still
/// be mounted. Anything that awaits first must capture the messenger instead.
extension BuildContextMessaging on BuildContext {
  void showMessage(String message, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(this).showMessage(message, action: action);

  void showFailure(Failure failure) =>
      ScaffoldMessenger.of(this).showFailure(failure, l10n);
}
