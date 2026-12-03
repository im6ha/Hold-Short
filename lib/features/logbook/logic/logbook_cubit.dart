import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/logbook/data/logbook_repository.dart';
import 'package:hold_short/features/logbook/data/models/logbook_models.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'logbook_state.dart';

/// Pilot Logbook: derived from incident and lesson progress.
class LogbookCubit extends Cubit<LogbookState> {
  LogbookCubit(this._repository) : super(const LogbookState()) {
    _subscriptions = [
      for (final stream in _repository.changeStreams) stream.listen((_) => _refresh()),
    ];
  }

  final LogbookRepository _repository;
  late final List<StreamSubscription<void>> _subscriptions;

  Future<void> load() async {
    emit(const LogbookState());
    try {
      final summary = await _repository.fetchSummary();
      if (isClosed) return;
      emit(LogbookState(status: LogbookStatus.loaded, summary: summary));
    } catch (_) {
      if (isClosed) return;
      emit(const LogbookState(status: LogbookStatus.failure, errorMessage: AppStrings.errorGeneric));
    }
  }

  void _refresh() {
    if (state.status == LogbookStatus.loaded) {
      emit(LogbookState(status: LogbookStatus.loaded, summary: _repository.buildSummary()));
    }
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
