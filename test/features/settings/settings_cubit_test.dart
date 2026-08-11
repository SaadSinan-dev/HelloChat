import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_chat/core/error/failure.dart';
import 'package:hello_chat/core/result/result.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';
import 'package:hello_chat/features/settings/domain/repositories/settings_repository.dart';
import 'package:hello_chat/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockSettingsRepository repository;

  setUpAll(() {
    registerFallbackValue(AppThemePreference.system);
    registerFallbackValue(AppLanguage.system);
  });

  setUp(() {
    repository = _MockSettingsRepository();
  });

  SettingsCubit buildCubit() => SettingsCubit(repository: repository);

  test('starts from defaults', () {
    expect(buildCubit().state, AppSettings.defaults);
  });

  blocTest<SettingsCubit, AppSettings>(
    'load emits the stored settings',
    setUp: () {
      when(repository.load).thenAnswer(
        (_) async => const Success(
          AppSettings(
            themePreference: AppThemePreference.dark,
            language: AppLanguage.arabic,
          ),
        ),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => const [
      AppSettings(
        themePreference: AppThemePreference.dark,
        language: AppLanguage.arabic,
      ),
    ],
  );

  blocTest<SettingsCubit, AppSettings>(
    'load keeps defaults when reading fails',
    setUp: () {
      when(repository.load)
          .thenAnswer((_) async => const Failed<AppSettings>(CacheFailure()));
    },
    build: buildCubit,
    act: (cubit) => cubit.load(),
    // Unreadable preferences are not an error worth a screen — system defaults
    // are a valid answer, so nothing is emitted at all.
    expect: () => <AppSettings>[],
  );

  blocTest<SettingsCubit, AppSettings>(
    'applies a theme change immediately, before the write completes',
    setUp: () {
      when(() => repository.saveThemePreference(any()))
          .thenAnswer((_) async => const Success(null));
    },
    build: buildCubit,
    act: (cubit) => cubit.setThemePreference(AppThemePreference.dark),
    expect: () => const [
      AppSettings(themePreference: AppThemePreference.dark),
    ],
  );

  blocTest<SettingsCubit, AppSettings>(
    'reverts the theme when the write fails',
    setUp: () {
      when(() => repository.saveThemePreference(any()))
          .thenAnswer((_) async => const Failed<void>(CacheFailure()));
    },
    build: buildCubit,
    act: (cubit) => cubit.setThemePreference(AppThemePreference.dark),
    // Optimistic, then rolled back: silently keeping a preference that was
    // never stored would come back wrong on the next launch.
    expect: () => const [
      AppSettings(themePreference: AppThemePreference.dark),
      AppSettings(),
    ],
  );

  blocTest<SettingsCubit, AppSettings>(
    'reverts the language when the write fails',
    setUp: () {
      when(() => repository.saveLanguage(any()))
          .thenAnswer((_) async => const Failed<void>(CacheFailure()));
    },
    build: buildCubit,
    act: (cubit) => cubit.setLanguage(AppLanguage.arabic),
    expect: () => const [
      AppSettings(language: AppLanguage.arabic),
      AppSettings(),
    ],
  );

  blocTest<SettingsCubit, AppSettings>(
    'changing one preference leaves the other untouched',
    setUp: () {
      when(repository.load).thenAnswer(
        (_) async =>
            const Success(AppSettings(language: AppLanguage.arabic)),
      );
      when(() => repository.saveThemePreference(any()))
          .thenAnswer((_) async => const Success(null));
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      await cubit.setThemePreference(AppThemePreference.light);
    },
    skip: 1,
    expect: () => const [
      AppSettings(
        themePreference: AppThemePreference.light,
        language: AppLanguage.arabic,
      ),
    ],
  );
}
