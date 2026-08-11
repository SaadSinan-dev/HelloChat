import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hello_chat/core/config/app_config.dart';
import 'package:hello_chat/core/extensions/build_context_x.dart';
import 'package:hello_chat/core/theme/app_tokens.dart';
import 'package:hello_chat/core/widgets/adaptive_content.dart';
import 'package:hello_chat/core/widgets/app_avatar.dart';
import 'package:hello_chat/features/settings/domain/entities/app_settings.dart';
import 'package:hello_chat/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:hello_chat/features/settings/presentation/settings_presentation.dart';

/// Profile and preferences.
///
/// The previous version listed five rows — Account, Chats, Notifications,
/// Storage, Help — none of which navigated anywhere. They are replaced by the
/// two settings this app genuinely has, both of which persist.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AdaptiveContent(
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          const _ProfileHeader(),
          _SectionLabel(l10n.settingsAppearance),
          BlocSelector<SettingsCubit, AppSettings, AppThemePreference>(
            selector: (settings) => settings.themePreference,
            builder: (context, preference) => _ThemeSelector(
              selected: preference,
            ),
          ),
          const Divider(height: AppSpacing.xl),
          _SectionLabel(l10n.settingsLanguage),
          BlocSelector<SettingsCubit, AppSettings, AppLanguage>(
            selector: (settings) => settings.language,
            builder: (context, language) => _LanguageSelector(
              selected: language,
            ),
          ),
          const Divider(height: AppSpacing.xl),
          _SectionLabel(l10n.settingsAbout),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.appName),
            subtitle: Text(l10n.settingsVersion(AppConfig.version)),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          const AppAvatar(
            name: AppConfig.currentUserName,
            radius: AppSizes.avatarRadiusLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppConfig.currentUserName,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            context.l10n.profileRole,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(
        label,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({required this.selected});

  final AppThemePreference selected;

  @override
  Widget build(BuildContext context) {
    // RadioGroup owns the selection and the callback; the tiles below only
    // declare their values. `RadioListTile.groupValue`/`onChanged` were
    // deprecated after Flutter 3.32.
    return RadioGroup<AppThemePreference>(
      groupValue: selected,
      onChanged: (value) {
        if (value == null) return;
        unawaited(context.read<SettingsCubit>().setThemePreference(value));
      },
      child: Column(
        children: [
          for (final preference in AppThemePreference.values)
            RadioListTile<AppThemePreference>(
              value: preference,
              secondary: Icon(preference.icon),
              title: Text(preference.label(context.l10n)),
            ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.selected});

  final AppLanguage selected;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<AppLanguage>(
      groupValue: selected,
      onChanged: (value) {
        if (value == null) return;
        unawaited(context.read<SettingsCubit>().setLanguage(value));
      },
      child: Column(
        children: [
          for (final language in AppLanguage.values)
            RadioListTile<AppLanguage>(
              value: language,
              title: Text(language.label(context.l10n)),
            ),
        ],
      ),
    );
  }
}
