import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/main.dart';
import 'package:hold_short/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('onboarding requires the disclaimer, then opens Home and the tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();

    await tester.pumpWidget(HoldShortApp(store: store));
    await tester.pumpAndSettle();

    // UI-01 Onboarding
    expect(find.text(AppStrings.onboardingHeadline), findsOneWidget);
    expect(find.text(AppStrings.getStarted), findsOneWidget);

    await tester.tap(find.text(AppStrings.acknowledgeDisclaimer));
    await tester.pump();
    await tester.tap(find.text(AppStrings.getStarted));
    await tester.pumpAndSettle();

    // UI-02 Home (seed data has an unfinished US Airways 1549 replay)
    expect(find.text(AppStrings.welcomeBack), findsOneWidget);
    expect(find.text('US Airways 1549'), findsOneWidget);
    expect(find.text(AppStrings.continueReplay), findsOneWidget);

    // Bottom navigation -> UI-03 Incident Library
    await tester.tap(find.text(AppStrings.navIncidents));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.librarySubtitle), findsOneWidget);
    expect(find.text('Qantas 32'), findsOneWidget);

    // -> UI-08 ATC Academy
    await tester.tap(find.text(AppStrings.navAcademy));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.academySubtitle), findsOneWidget);

    // -> UI-09 Logbook
    await tester.tap(find.text(AppStrings.navLogbook));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logbookSubtitle), findsOneWidget);
  });
}
