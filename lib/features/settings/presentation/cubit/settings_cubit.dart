import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';
import 'package:hello_chat/features/settings/domain/repositories/settings_repository.dart';

/// Holds user preferences for the lifetime of the app.
///
/// The state is the settings object itself — there is no loading or error
/// variant, because [AppSettings.defaults] is always a valid answer. A failed
/// read means the user sees system defaults, which is correct behaviour rather
/// than an error worth a screen.
class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit({required SettingsRepository repository})
      : _repository = repository,
        super(AppSettings.defaults);

  final SettingsRepository _repository;

  Future<void> load() async {
    final result = await _repository.load();
    if (isClosed) return;
    if (result case Success(:final value)) emit(value);
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    await _applyOptimistically(
      state.copyWith(themePreference: preference),
      () => _repository.saveThemePreference(preference),
    );
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _applyOptimistically(
      state.copyWith(language: language),
      () => _repository.saveLanguage(language),
    );
  }

  /// Applies [next] immediately, then reverts if the write fails.
  ///
  /// Waiting for the disk before repainting would make every theme tap feel
  /// laggy; silently keeping a preference that was never stored would be worse,
  /// because it would come back wrong on the next launch.
  Future<void> _applyOptimistically(
    AppSettings next,
    Future<Result<void>> Function() persist,
  ) async {
    final previous = state;
    emit(next);

    final result = await persist();
    if (isClosed) return;
    if (!result.isSuccess) emit(previous);
  }
}
