import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hello_chat/core/di/injector.dart';
import 'package:hello_chat/core/l10n/generated/app_localizations.dart';
import 'package:hello_chat/core/theme/app_theme.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';
import 'package:hello_chat/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:hello_chat/features/settings/presentation/settings_presentation.dart';

/// Root widget.
///
/// [router] is injected rather than built here so that this widget stays
/// stateless and can be pumped in a widget test against a throwaway router.
class HelloChatApp extends StatelessWidget {
  const HelloChatApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    // Provided above MaterialApp because the settings it holds decide the
    // theme and locale of everything below it.
    return BlocProvider.value(
      value: getIt<SettingsCubit>(),
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          return MaterialApp.router(
            // Resolved through the delegates, so the task-switcher title is
            // localised rather than a hardcoded English string.
            onGenerateTitle: (context) => AppLocalizations.of(context).appName,
            routerConfig: router,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themePreference.themeMode,
            // Null means "follow the device", which lets Flutter run its own
            // locale resolution against `supportedLocales`.
            locale: settings.language.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
