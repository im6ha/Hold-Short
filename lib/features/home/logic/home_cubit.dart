import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'home_state.dart';

/// Home: the unfinished replay ("Continue learning") and the featured incident.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._incidents, this._billing) : super(const HomeState()) {
    _subscriptions = [
      _incidents.changes.listen((_) => _refresh()),
      _billing.proChanges.listen((_) => _refresh()),
    ];
  }

  final IncidentRepository _incidents;
  final BillingRepository _billing;
  late final List<StreamSubscription<dynamic>> _subscriptions;

  Future<void> load() async {
    emit(const HomeState());
    try {
      await _incidents.fetchIncidents();
      if (isClosed) return;
      emit(_buildLoaded());
    } catch (_) {
      if (isClosed) return;
      emit(const HomeState(status: HomeStatus.failure, errorMessage: AppStrings.errorGeneric));
    }
  }

  void _refresh() {
    if (state.status == HomeStatus.loaded) emit(_buildLoaded());
  }

  HomeState _buildLoaded() {
    final isPro = _billing.isPro;

    IncidentEntry? continueEntry;
    final latest = _incidents.latestProgress;
    if (latest != null) {
      final incident = _incidents.findById(latest.incidentId);
      if (incident != null) continueEntry = _incidents.entryFor(incident, isPro: isPro);
    }

    IncidentEntry? featuredEntry;
    final featured = _incidents.featuredIncident;
    if (featured != null) featuredEntry = _incidents.entryFor(featured, isPro: isPro);

    return HomeState(
      status: HomeStatus.loaded,
      continueEntry: continueEntry,
      featuredEntry: featuredEntry,
      isPro: isPro,
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
