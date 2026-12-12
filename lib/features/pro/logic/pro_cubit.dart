import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';

part 'pro_state.dart';

/// "Upgrade to Pro": price loading, simulated purchase and restore.
class ProCubit extends Cubit<ProState> {
  ProCubit(BillingRepository billing)
      : _billing = billing,
        super(ProState(isPro: billing.isPro));

  final BillingRepository _billing;

  /// Signed-in users receive Pro access through their server-side role.
  bool get usesServerRole => _billing.usesServerRole;

  Future<void> load() async {
    emit(state.copyWith(priceStatus: PriceStatus.loading));
    try {
      final price = await _billing.fetchPrice();
      if (isClosed) return;
      emit(state.copyWith(priceStatus: PriceStatus.ready, price: price));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(priceStatus: PriceStatus.failure));
    }
  }

  Future<void> purchase() async {
    if (usesServerRole || state.isBusy || state.isPro || state.priceStatus != PriceStatus.ready) return;
    emit(state.copyWith(activity: ProActivity.purchasing));
    try {
      await _billing.purchase();
      if (isClosed) return;
      emit(state.copyWith(isPro: _billing.isPro, activity: ProActivity.idle, event: _billing.isPro ? ProEvent.purchased : ProEvent.purchaseFailed));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(activity: ProActivity.idle, event: ProEvent.purchaseFailed));
    }
  }

  Future<void> restore() async {
    if (state.isBusy) return;
    emit(state.copyWith(activity: ProActivity.restoring));
    try {
      final result = await _billing.restore();
      if (isClosed) return;
      if (result == RestoreResult.restored) {
        emit(state.copyWith(isPro: true, activity: ProActivity.idle, event: ProEvent.restored));
      } else {
        emit(state.copyWith(activity: ProActivity.idle, event: ProEvent.nothingToRestore));
      }
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(activity: ProActivity.idle, event: ProEvent.purchaseFailed));
    }
  }
}
