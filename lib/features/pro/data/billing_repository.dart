import 'dart:async';

import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/database/local_store.dart';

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

  bool get isPro => _store.getBool(_proKey);

  Stream<bool> get proChanges => _proChanges.stream;

  /// Price string as it would come from the Play Store.
  Future<String> fetchPrice() async {
    await Future<void>.delayed(latency);
    return AppConfig.proPrice;
  }

  Future<void> purchase() async {
    await Future<void>.delayed(purchaseLatency);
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
