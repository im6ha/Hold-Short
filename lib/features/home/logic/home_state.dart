part of 'home_cubit.dart';

enum HomeStatus { loading, loaded, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.continueEntry,
    this.featuredEntry,
    this.isPro = false,
    this.errorMessage,
  });

  final HomeStatus status;

  /// The unfinished replay, or null when there is nothing to continue.
  final IncidentEntry? continueEntry;
  final IncidentEntry? featuredEntry;
  final bool isPro;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, continueEntry, featuredEntry, isPro, errorMessage];
}
