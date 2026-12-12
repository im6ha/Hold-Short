import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/features/settings/presentation/widgets/contact_feedback_sheet.dart';
import 'package:hold_short/features/settings/presentation/widgets/info_sheet.dart';
import 'package:hold_short/features/settings/presentation/widgets/settings_section.dart';
import 'package:hold_short/features/settings/presentation/widgets/settings_tile.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-10 Settings: appearance, preferences and information about the app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            final cubit = context.read<SettingsCubit>();
            final user = context.select((AuthCubit auth) => auth.state.user);

            Widget themeTile(ThemeMode mode, IconData icon, String label) {
              final selected = state.themeMode == mode;
              return SettingsTile(
                icon: icon,
                label: label,
                selected: selected,
                trailing: AppRadioDot(selected: selected),
                onTap: () => cubit.setThemeMode(mode),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(8, 4, AppSpacing.screen, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: AppStrings.back,
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.textPrimary),
                    ),
                    const SizedBox(width: 4),
                    Text(AppStrings.settingsTitle, style: t.screenTitle),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16, top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (user != null) ...[
                        SettingsSection(
                          title: AppStrings.account,
                          children: [
                            SettingsTile(
                              icon: Icons.person_outline,
                              label: user.nickname,
                              subtitle: user.usesGoogle
                                  ? '${user.email} · ${AppStrings.signedInWithGoogle}'
                                  : user.email,
                            ),
                            SettingsTile(
                              icon: Icons.logout,
                              label: AppStrings.signOut,
                              onTap: () => _confirmSignOut(context),
                              trailing: Icon(Icons.chevron_right, size: 24, color: p.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                      ],
                      SettingsSection(
                        title: AppStrings.appearance,
                        children: [
                          themeTile(ThemeMode.system, Icons.desktop_windows_outlined, AppStrings.systemDefault),
                          themeTile(ThemeMode.light, Icons.wb_sunny_outlined, AppStrings.lightMode),
                          themeTile(ThemeMode.dark, Icons.dark_mode_outlined, AppStrings.darkMode),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SettingsSection(
                        title: AppStrings.language,
                        children: [
                          SettingsTile(
                            icon: Icons.language,
                            label: AppStrings.english,
                            subtitle: state.locale.languageCode == 'en'
                                ? AppStrings.languageSubtitle
                                : null,
                            selected: state.locale.languageCode == 'en',
                            trailing: AppRadioDot(selected: state.locale.languageCode == 'en'),
                            onTap: () => cubit.setLocale(const Locale('en')),
                          ),
                          SettingsTile(
                            icon: Icons.translate,
                            label: AppStrings.french,
                            subtitle: state.locale.languageCode == 'fr'
                                ? AppStrings.languageSubtitle
                                : null,
                            selected: state.locale.languageCode == 'fr',
                            trailing: AppRadioDot(selected: state.locale.languageCode == 'fr'),
                            onTap: () => cubit.setLocale(const Locale('fr')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SettingsSection(
                        title: AppStrings.preferences,
                        children: [
                          SettingsTile(
                            icon: Icons.volume_up_outlined,
                            label: AppStrings.soundEffects,
                            onTap: () => cubit.setSoundEnabled(!state.soundEnabled),
                            trailing: AppToggle(
                              value: state.soundEnabled,
                              label: AppStrings.soundEffects,
                              onChanged: cubit.setSoundEnabled,
                            ),
                          ),
                          SettingsTile(
                            icon: Icons.vibration,
                            label: AppStrings.hapticFeedback,
                            onTap: () => cubit.setHapticEnabled(!state.hapticEnabled),
                            trailing: AppToggle(
                              value: state.hapticEnabled,
                              label: AppStrings.hapticFeedback,
                              onChanged: cubit.setHapticEnabled,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SettingsSection(
                        title: AppStrings.aboutTheApplication,
                        children: [
                          _linkTile(
                            Icons.info_outline,
                            AppStrings.aboutHoldShort,
                            () => showInfoSheet(
                              context,
                              title: AppStrings.aboutHoldShort,
                              paragraphs: AppStrings.aboutBody,
                            ),
                            p,
                          ),
                          _linkTile(
                            Icons.description_outlined,
                            AppStrings.educationalDisclaimer,
                            () => showInfoSheet(
                              context,
                              title: AppStrings.educationalDisclaimer,
                              paragraphs: AppStrings.disclaimerBody,
                            ),
                            p,
                          ),
                          _linkTile(
                            Icons.verified_user_outlined,
                            AppStrings.privacyPolicy,
                            () => showInfoSheet(
                              context,
                              title: AppStrings.privacyPolicy,
                              paragraphs: AppStrings.privacyBody,
                            ),
                            p,
                          ),
                          _linkTile(
                            Icons.chat_bubble_outline,
                            AppStrings.contactFeedback,
                            () => showContactFeedbackSheet(context),
                            p,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      SectionLabel(AppStrings.applicationInformation),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.amber,
                              borderRadius: BorderRadius.circular(AppRadius.tile),
                            ),
                            child: Text(
                              'HOLD\nSHORT',
                              textAlign: TextAlign.center,
                              style: t.caption.copyWith(
                                color: p.onAmber,
                                fontSize: 9,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.appName, style: t.heading),
                              const SizedBox(height: 2),
                              Text('${AppStrings.version} ${AppConstants.appVersion}', style: t.small),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
        title: Text(AppStrings.signOutTitle, style: context.text.heading),
        content: Text(AppStrings.signOutBody, style: context.text.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(foregroundColor: p.textSecondary),
            child: Text(AppStrings.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: p.amberText),
            child: Text(AppStrings.signOut),
          ),
        ],
      ),
    );
    // The router sends the user to the login screen once the session ends.
    if (confirmed == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  Widget _linkTile(IconData icon, String label, VoidCallback onTap, AppPalette p) {
    return SettingsTile(
      icon: icon,
      label: label,
      onTap: onTap,
      trailing: Icon(Icons.chevron_right, size: 24, color: p.textSecondary),
    );
  }
}
