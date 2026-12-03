import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/academy/data/lesson_repository.dart';
import 'package:hold_short/features/academy/data/models/lesson.dart';
import 'package:hold_short/features/academy/data/models/lesson_entry.dart';
import 'package:hold_short/l10n/app_strings.dart';

part 'academy_state.dart';

/// ATC Academy: lessons list and overall academy progress.
class AcademyCubit extends Cubit<AcademyState> {
  AcademyCubit(this._lessons) : super(const AcademyState()) {
    _subscription = _lessons.changes.listen((_) => _refresh());
  }

  final LessonRepository _lessons;
  late final StreamSubscription<void> _subscription;

  Future<void> load() async {
    emit(const AcademyState());
    try {
      final entries = await _lessons.fetchLessons();
      if (isClosed) return;
      emit(AcademyState(status: AcademyStatus.loaded, entries: entries));
    } catch (_) {
      if (isClosed) return;
      emit(const AcademyState(status: AcademyStatus.failure, errorMessage: AppStrings.errorGeneric));
    }
  }

  void _refresh() {
    if (state.status == AcademyStatus.loaded) {
      emit(AcademyState(status: AcademyStatus.loaded, entries: _lessons.entries));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
