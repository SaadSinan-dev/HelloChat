import 'package:equatable/equatable.dart';

/// Appearance preference.
///
/// Deliberately not Flutter's `ThemeMode`: the domain layer does not import
/// Flutter, so that these rules stay usable from a test, a CLI, or a future
/// non-Flutter target. The presentation layer maps this to `ThemeMode`.
enum AppThemePreference { system, light, dark }

/// Language preference. `system` defers to the device locale, falling back to
/// English when the device speaks neither supported language.
enum AppLanguage { system, english, arabic }

/// User preferences that survive a restart.
final class AppSettings extends Equatable {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.language = AppLanguage.system,
  });

  static const AppSettings defaults = AppSettings();

  final AppThemePreference themePreference;
  final AppLanguage language;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    AppLanguage? language,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [themePreference, language];
}
