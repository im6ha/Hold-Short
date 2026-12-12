import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Compact language switcher available before and after sign-in.
class AppLanguageSelector extends StatelessWidget {
  const AppLanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.locale != current.locale,
      builder: (context, state) {
        return PopupMenuButton<String>(
          tooltip: AppStrings.language,
          onSelected: (code) => context.read<SettingsCubit>().setLocale(Locale(code)),
          itemBuilder: (_) => [
            PopupMenuItem<String>(
              value: 'en',
              child: Row(
                children: [
                  const Text('English'),
                  const Spacer(),
                  if (state.locale.languageCode == 'en')
                    const Icon(Icons.check, size: 18),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'fr',
              child: Row(
                children: [
                  const Text('Français'),
                  const Spacer(),
                  if (state.locale.languageCode == 'fr')
                    const Icon(Icons.check, size: 18),
                ],
              ),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, size: 18),
                const SizedBox(width: 5),
                Text(state.locale.languageCode.toUpperCase()),
                const SizedBox(width: 2),
                const Icon(Icons.keyboard_arrow_down, size: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
