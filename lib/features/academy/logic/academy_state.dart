part of 'academy_cubit.dart';

enum AcademyStatus { loading, loaded, failure }

class AcademyState extends Equatable {
  const AcademyState({
    this.status = AcademyStatus.loading,
    this.entries = const [],
    this.errorMessage,
  });

  final AcademyStatus status;
  final List<LessonEntry> entries;
  final String? errorMessage;

  int get totalCount => entries.length;

  int get completedCount => entries.where((e) => e.status == LessonStatus.completed).length;

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  int get progressPercent => (progress * 100).round();

  @override
  List<Object?> get props => [status, entries, errorMessage];
}
