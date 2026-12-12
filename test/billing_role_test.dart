import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/features/auth/data/models/auth_user.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('server role overrides legacy local Pro flag and local purchase cannot elevate a regular account', () async {
    SharedPreferences.setMockInitialValues({'billing.pro_unlocked': true});
    final store = await LocalStore.open();
    final billing = BillingRepository(
      store,
      latency: Duration.zero,
      purchaseLatency: Duration.zero,
    );
    addTearDown(billing.dispose);

    billing.setAccountRole(UserRole.regular);
    expect(billing.isPro, isFalse);

    await billing.purchase();
    expect(billing.isPro, isFalse);

    billing.setAccountRole(UserRole.pro);
    expect(billing.isPro, isTrue);

    billing.setAccountRole(UserRole.admin);
    expect(billing.isPro, isFalse);
  });
}
