import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/data/models/incident_entry.dart';
import 'package:hold_short/features/pro/data/billing_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'incident_library_state.dart';

/// Incident Library: loading, search, category chips, sort and status filter.
class IncidentLibraryCubit extends Cubit<IncidentLibraryState> {
  IncidentLibraryCubit(this._incidents, this._billing) : super(const IncidentLibraryState()) {
    _subscriptions = [
      _incidents.changes.listen((_) => _refresh()),
      _billing.proChanges.listen((_) => _refresh()),
    ];
  }

  final IncidentRepository _incidents;
  final BillingRepository _billing;
  late final List<StreamSubscription<dynamic>> _subscriptions;

  Future<void> load() async {
    emit(state.copyWith(status: LibraryStatus.loading));
    try {
      final incidents = await _incidents.fetchIncidents();
      if (isClosed) return;
      emit(state.copyWith(status: LibraryStatus.loaded, entries: _buildEntries(incidents)));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(status: LibraryStatus.failure, errorMessage: AppStrings.errorGeneric));
    }
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  /// `null` selects "All".
  void selectCategory(IncidentCategory? category) {
    emit(state.copyWith(category: category, clearCategory: category == null));
  }

  void setSort(IncidentSort sort) => emit(state.copyWith(sort: sort));

  void setStatusFilter(IncidentStatusFilter filter) => emit(state.copyWith(statusFilter: filter));

  void resetFilters() {
    emit(
      state.copyWith(
        query: '',
        clearCategory: true,
        sort: IncidentSort.recommended,
        statusFilter: IncidentStatusFilter.all,
      ),
    );
  }

  void _refresh() {
    if (state.status == LibraryStatus.loaded) {
      emit(state.copyWith(entries: _buildEntries(_incidents.incidents)));
    }
  }

  List<IncidentEntry> _buildEntries(List<Incident> incidents) {
    final isPro = _billing.isPro;
    return [for (final incident in incidents) _incidents.entryFor(incident, isPro: isPro)];
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
