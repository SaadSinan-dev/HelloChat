import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';

/// Persistence for user preferences.
abstract interface class SettingsRepository {
  /// Reads stored preferences, falling back to [AppSettings.defaults] when
  /// nothing has been saved yet.
  Future<Result<AppSettings>> load();

  Future<Result<void>> saveThemePreference(AppThemePreference preference);

  Future<Result<void>> saveLanguage(AppLanguage language);
}
