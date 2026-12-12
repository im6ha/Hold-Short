part of 'incident_library_cubit.dart';

enum LibraryStatus { loading, loaded, failure }

enum IncidentSort {
  recommended('Recommended'),
  newest('Newest first'),
  shortest('Shortest first'),
  easiest('Easiest first');

  const IncidentSort(this.label);

  final String label;

  String get localizedLabel => switch (this) {
        IncidentSort.recommended => AppStrings.sortRecommended,
        IncidentSort.newest => AppStrings.sortNewest,
        IncidentSort.shortest => AppStrings.sortShortest,
        IncidentSort.easiest => AppStrings.sortEasiest,
      };
}

enum IncidentStatusFilter {
  all('All'),
  notStarted('Not started'),
  inProgress('In progress'),
  completed('Completed');

  const IncidentStatusFilter(this.label);

  final String label;

  String get localizedLabel => switch (this) {
        IncidentStatusFilter.all => AppStrings.allCategories,
        IncidentStatusFilter.notStarted => AppStrings.notStarted,
        IncidentStatusFilter.inProgress => AppStrings.inProgress,
        IncidentStatusFilter.completed => AppStrings.completed,
      };
}

class IncidentLibraryState extends Equatable {
  const IncidentLibraryState({
    this.status = LibraryStatus.loading,
    this.entries = const [],
    this.query = '',
    this.category,
    this.sort = IncidentSort.recommended,
    this.statusFilter = IncidentStatusFilter.all,
    this.errorMessage,
  });

  final LibraryStatus status;
  final List<IncidentEntry> entries;
  final String query;

  /// `null` means the "All" chip.
  final IncidentCategory? category;
  final IncidentSort sort;
  final IncidentStatusFilter statusFilter;
  final String? errorMessage;

  /// Entries after search, category, status filter and sorting.
  List<IncidentEntry> get visibleEntries {
    Iterable<IncidentEntry> result = entries;

    if (category != null) {
      result = result.where((e) => e.incident.category == category);
    }
    if (query.trim().isNotEmpty) {
      result = result.where((e) => e.incident.matches(query));
    }
    switch (statusFilter) {
      case IncidentStatusFilter.all:
        break;
      case IncidentStatusFilter.notStarted:
        result = result.where((e) => e.status == IncidentStatus.notStarted);
      case IncidentStatusFilter.inProgress:
        result = result.where((e) => e.status == IncidentStatus.inProgress);
      case IncidentStatusFilter.completed:
        result = result.where((e) => e.status == IncidentStatus.completed);
    }

    final sorted = result.toList();
    switch (sort) {
      case IncidentSort.recommended:
        break;
      case IncidentSort.newest:
        sorted.sort((a, b) => b.incident.year.compareTo(a.incident.year));
      case IncidentSort.shortest:
        sorted.sort((a, b) => a.incident.durationMinutes.compareTo(b.incident.durationMinutes));
      case IncidentSort.easiest:
        sorted.sort(
          (a, b) => a.incident.difficulty.index.compareTo(b.incident.difficulty.index),
        );
    }
    return sorted;
  }

  /// The big featured card is shown unless a search or status filter is active.
  IncidentEntry? get featuredEntry {
    if (query.trim().isNotEmpty || statusFilter != IncidentStatusFilter.all) return null;
    for (final entry in entries) {
      if (entry.incident.id != AppConfig.featuredIncidentId) continue;
      if (category != null && entry.incident.category != category) return null;
      return entry;
    }
    return null;
  }

  /// True when sorting or the status filter differs from the default
  /// (drives the dot on the filter button).
  bool get hasSortOrStatusFilter =>
      sort != IncidentSort.recommended || statusFilter != IncidentStatusFilter.all;

  bool get hasActiveFilters =>
      hasSortOrStatusFilter || category != null || query.trim().isNotEmpty;

  IncidentLibraryState copyWith({
    LibraryStatus? status,
    List<IncidentEntry>? entries,
    String? query,
    IncidentCategory? category,
    bool clearCategory = false,
    IncidentSort? sort,
    IncidentStatusFilter? statusFilter,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return IncidentLibraryState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      sort: sort ?? this.sort,
      statusFilter: statusFilter ?? this.statusFilter,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, entries, query, category, sort, statusFilter, errorMessage];
}
