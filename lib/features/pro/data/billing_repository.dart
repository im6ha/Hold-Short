import 'dart:async';

import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/database/local_store.dart';
import 'package:hold_short/features/auth/data/models/auth_user.dart';

enum RestoreResult { restored, nothingToRestore }

/// Simulated Google Play Billing. There is no real store here: the price is a
/// dummy value and a "purchase" just flips a persisted flag after a delay.
class BillingRepository {
  BillingRepository(
    this._store, {
    this.latency = AppConfig.simulatedLatency,
    this.purchaseLatency = AppConfig.purchaseLatency,
  });

  static const String _proKey = 'billing.pro_unlocked';

  final LocalStore _store;
  final Duration latency;
  final Duration purchaseLatency;

  final StreamController<bool> _proChanges = StreamController<bool>.broadcast();
  UserRole? _accountRole;

  /// Once signed in, the database role is authoritative; the legacy local flag
  /// is only retained for older isolated/demo flows without an account role.
  UserRole? get accountRole => _accountRole;
  bool get usesServerRole => _accountRole != null;
  bool get isPro => _accountRole == null ? _store.getBool(_proKey) : _accountRole == UserRole.pro;

  void setAccountRole(UserRole? role) {
    final before = isPro;
    _accountRole = role;
    if (before != isPro && !_proChanges.isClosed) _proChanges.add(isPro);
  }

  Stream<bool> get proChanges => _proChanges.stream;

  /// Price string as it would come from the Play Store.
  Future<String> fetchPrice() async {
    await Future<void>.delayed(latency);
    return AppConfig.proPrice;
  }

  Future<void> purchase() async {
    await Future<void>.delayed(purchaseLatency);
    // A signed-in account can only receive Pro through its server role.
    if (_accountRole != null) return;
    await _store.setBool(_proKey, true);
    if (!_proChanges.isClosed) _proChanges.add(true);
  }

  Future<RestoreResult> restore() async {
    await Future<void>.delayed(latency);
    if (isPro) {
      if (!_proChanges.isClosed) _proChanges.add(true);
      return RestoreResult.restored;
    }
    return RestoreResult.nothingToRestore;
  }

  void dispose() {
    _proChanges.close();
  }
}
