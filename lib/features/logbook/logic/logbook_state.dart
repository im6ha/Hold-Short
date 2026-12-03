part of 'logbook_cubit.dart';

enum LogbookStatus { loading, loaded, failure }

class LogbookState extends Equatable {
  const LogbookState({
    this.status = LogbookStatus.loading,
    this.summary,
    this.errorMessage,
  });

  final LogbookStatus status;
  final LogbookSummary? summary;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, summary, errorMessage];
}
