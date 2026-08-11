import 'package:hello_chat/core/data/repository_boundary.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';
import 'package:hello_chat/features/settings/domain/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences stored as enum names in `SharedPreferences`.
///
/// Names rather than indices: reordering an enum would silently reinterpret
/// every stored value, and that is the kind of bug that only shows up on
/// someone else's device after an update.
///
/// This repository has no separate data source. There is nothing to abstract —
/// `SharedPreferences` is already the platform's key-value interface, and
/// wrapping it in a second one would add a file without adding a seam.
final class SettingsRepositoryImpl
    with RepositoryBoundary
    implements SettingsRepository {
  SettingsRepositoryImpl({
    required SharedPreferences preferences,
    required this.logger,
  }) : _preferences = preferences;

  static const String _themeKey = 'settings.themePreference';
  static const String _languageKey = 'settings.language';

  final SharedPreferences _preferences;

  @override
  final AppLogger logger;

  @override
  Future<Result<AppSettings>> load() {
    return guard(
      () async => AppSettings(
        themePreference: _readEnum(
          _themeKey,
          AppThemePreference.values,
          AppThemePreference.system,
        ),
        language: _readEnum(
          _languageKey,
          AppLanguage.values,
          AppLanguage.system,
        ),
      ),
      description: 'Loading settings',
    );
  }

  @override
  Future<Result<void>> saveThemePreference(AppThemePreference preference) {
    return guard(
      () => _preferences.setString(_themeKey, preference.name),
      description: 'Saving theme preference',
    );
  }

  @override
  Future<Result<void>> saveLanguage(AppLanguage language) {
    return guard(
      () => _preferences.setString(_languageKey, language.name),
      description: 'Saving language',
    );
  }

  /// Falls back rather than throwing on an unrecognised value, so a preference
  /// written by a newer build degrades to the default instead of blocking
  /// startup.
  T _readEnum<T extends Enum>(String key, List<T> values, T fallback) {
    final stored = _preferences.getString(key);
    if (stored == null) return fallback;
    return values.firstWhere(
      (value) => value.name == stored,
      orElse: () => fallback,
    );
  }
}
