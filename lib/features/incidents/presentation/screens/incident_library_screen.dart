import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident_enums.dart';
import 'package:hold_short/features/incidents/logic/incident_library_cubit.dart';
import 'package:hold_short/features/incidents/presentation/widgets/category_chip.dart';
import 'package:hold_short/features/incidents/presentation/widgets/featured_incident_card.dart';
import 'package:hold_short/features/incidents/presentation/widgets/incident_card.dart';
import 'package:hold_short/features/incidents/presentation/widgets/incident_filter_sheet.dart';
import 'package:hold_short/features/incidents/presentation/widgets/incident_navigation.dart';
import 'package:hold_short/features/incidents/presentation/widgets/incident_search_field.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-03 Incident Library: search, category chips, featured card and list.
class IncidentLibraryScreen extends StatelessWidget {
  const IncidentLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocBuilder<IncidentLibraryCubit, IncidentLibraryState>(
      builder: (context, state) {
        final cubit = context.read<IncidentLibraryCubit>();
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.libraryTitle, style: t.screenTitle),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.librarySubtitle,
                          style: t.bodyLarge.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  HeaderIconTile(
                    icon: Icons.tune,
                    tooltip: AppStrings.filterTooltip,
                    showDot: state.hasSortOrStatusFilter,
                    onTap: () => showIncidentFilterSheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: IncidentSearchField(),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                children: [
                  CategoryChip(
                    label: AppStrings.allCategories,
                    selected: state.category == null,
                    onTap: () => cubit.selectCategory(null),
                  ),
                  for (final category in IncidentCategory.values) ...[
                    const SizedBox(width: 8),
                    CategoryChip(
                      label: AppStrings.incidentCategoryLabel(category.name),
                      selected: state.category == category,
                      onTap: () => cubit.selectCategory(category),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._content(context, state),
          ],
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, IncidentLibraryState state) {
    final t = context.text;
    final p = context.palette;
    final cubit = context.read<IncidentLibraryCubit>();

    switch (state.status) {
      case LibraryStatus.loading:
        return const [SizedBox(height: 40), LoadingView()];
      case LibraryStatus.failure:
        return [ErrorView(message: state.errorMessage, onRetry: cubit.load)];
      case LibraryStatus.loaded:
        break;
    }

    final visible = state.visibleEntries;
    final featured = state.featuredEntry;
    final count = visible.length;

    return [
      if (featured != null) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: FeaturedIncidentCard(
            entry: featured,
            onExplore: () => openIncident(context, featured),
          ),
        ),
        const SizedBox(height: 28),
      ],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Row(
          children: [
            Expanded(child: Text(AppStrings.allIncidents, style: t.sectionTitle)),
            Text(
              '$count ${count == 1 ? AppStrings.replaySingular : AppStrings.replaysCount}',
              style: t.caption.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.6),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      if (visible.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.search_off, size: 40, color: p.textSecondary),
              const SizedBox(height: 12),
              Text(AppStrings.noResultsTitle, style: t.itemTitle),
              const SizedBox(height: 4),
              Text(
                AppStrings.noResultsBody,
                textAlign: TextAlign.center,
                style: t.small,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: cubit.resetFilters,
                style: TextButton.styleFrom(foregroundColor: p.cyan),
                child: Text(AppStrings.clearFilters),
              ),
            ],
          ),
        )
      else
        for (final entry in visible)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 12),
            child: IncidentCard(entry: entry, onTap: () => openIncident(context, entry)),
          ),
    ];
  }
}
