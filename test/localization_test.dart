import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/core/services/feedback_service.dart';
import 'package:hold_short/features/settings/data/settings_repository.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppStrings.setLocale(const Locale('en'));
  });

  test('English is the default app language', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsRepository(LocalStore(preferences));

    expect(repository.readLocale(), const Locale('en'));
    expect(AppStrings.settingsTitle, 'Settings');
  });

  test('French language preference is persisted and restored', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsRepository(LocalStore(preferences));

    await repository.writeLocale(const Locale('fr'));

    expect(preferences.getString('settings.locale'), 'fr');
    expect(repository.readLocale(), const Locale('fr'));
  });

  test('unsupported stored language falls back to English', () async {
    SharedPreferences.setMockInitialValues({'settings.locale': 'es'});
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsRepository(LocalStore(preferences));

    expect(repository.readLocale(), const Locale('en'));
  });



  test('saved French preference is applied when SettingsCubit starts', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsRepository(LocalStore(preferences));
    await repository.writeLocale(const Locale('fr'));

    final cubit = SettingsCubit(repository, FeedbackService.silent());

    expect(cubit.state.locale, const Locale('fr'));
    expect(AppStrings.settingsTitle, 'Paramètres');
    await cubit.close();
  });

  test('SettingsCubit applies and persists a language change', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = SettingsRepository(LocalStore(preferences));
    final cubit = SettingsCubit(repository, FeedbackService.silent());

    await cubit.setLocale(const Locale('fr'));

    expect(cubit.state.locale, const Locale('fr'));
    expect(preferences.getString('settings.locale'), 'fr');
    expect(AppStrings.settingsTitle, 'Paramètres');
    await cubit.close();
  });

  test('bundled ATC lesson content is translated in French', () {
    AppStrings.setLocale(const Locale('fr'));
    expect(
      AppStrings.lessonTitle('traffic-sequencing', 'Traffic Sequencing'),
      'Séquençage du trafic à l’arrivée',
    );
    expect(
      AppStrings.lessonPrompt('ts-1', 'English fallback'),
      'Deux aéronefs se dirigent vers la même piste. Que doit faire le contrôleur en premier ?',
    );
    expect(AppStrings.lessonOption('ts-1', 0, 'English fallback'), 'Établir un ordre d’arrivée');
  });

  test('AppStrings switches between English and French', () {
    AppStrings.setLocale(const Locale('fr'));
    expect(AppStrings.settingsTitle, 'Paramètres');
    expect(AppStrings.navHome, 'Accueil');
    expect(AppStrings.passwordTooShort(8), 'Le mot de passe doit contenir au moins 8 caractères.');
    expect(AppStrings.aboutBody.first, startsWith('Hold Short vous permet'));

    AppStrings.setLocale(const Locale('en'));
    expect(AppStrings.settingsTitle, 'Settings');
    expect(AppStrings.navHome, 'Home');
  });
}
