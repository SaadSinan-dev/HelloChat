import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/core/theme/app_theme.dart';

/// Pumps [child] inside the minimum real app scaffolding.
///
/// The theme is the production one rather than a stub, because widgets read
/// `ChatColors` from it — a bare `MaterialApp` would fail the assertion in
/// `context.chatColors`, and a test that has to fake the theme is not testing
/// what ships.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget child, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) {
    return pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }
}
