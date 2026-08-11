import 'package:flutter/material.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';

/// Maps domain preferences onto Flutter types and localised labels.
///
/// This adapter is the reason [AppThemePreference] and [AppLanguage] can stay
/// free of Flutter imports: the translation happens once, here, at the boundary.
extension AppThemePreferenceX on AppThemePreference {
  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  String label(AppLocalizations l10n) => switch (this) {
        AppThemePreference.system => l10n.themeSystem,
        AppThemePreference.light => l10n.themeLight,
        AppThemePreference.dark => l10n.themeDark,
      };

  IconData get icon => switch (this) {
        AppThemePreference.system => Icons.brightness_auto_outlined,
        AppThemePreference.light => Icons.light_mode_outlined,
        AppThemePreference.dark => Icons.dark_mode_outlined,
      };
}

extension AppLanguageX on AppLanguage {
  /// Null means "follow the device", which is what `MaterialApp.locale`
  /// expects in order to run its own locale resolution.
  Locale? get locale => switch (this) {
        AppLanguage.system => null,
        AppLanguage.english => const Locale('en'),
        AppLanguage.arabic => const Locale('ar'),
      };

  String label(AppLocalizations l10n) => switch (this) {
        AppLanguage.system => l10n.languageSystem,
        AppLanguage.english => l10n.languageEnglish,
        AppLanguage.arabic => l10n.languageArabic,
      };
}
