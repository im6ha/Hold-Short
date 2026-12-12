import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/logic/incident_library_cubit.dart';
import 'package:hold_short/features/incidents/presentation/widgets/category_chip.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Opens the filter & sort bottom sheet for the Incident Library.
Future<void> showIncidentFilterSheet(BuildContext context) {
  final cubit = context.read<IncidentLibraryCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(value: cubit, child: const IncidentFilterSheet()),
  );
}

class IncidentFilterSheet extends StatelessWidget {
  const IncidentFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocBuilder<IncidentLibraryCubit, IncidentLibraryState>(
      builder: (context, state) {
        final cubit = context.read<IncidentLibraryCubit>();
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 20, AppSpacing.screen, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(AppStrings.filterTitle, style: t.sectionTitle)),
                  TextButton(
                    onPressed: state.hasSortOrStatusFilter
                        ? () {
                            cubit.setSort(IncidentSort.recommended);
                            cubit.setStatusFilter(IncidentStatusFilter.all);
                          }
                        : null,
                    style: TextButton.styleFrom(foregroundColor: p.cyan),
                    child: Text(AppStrings.resetFilters),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SectionLabel(AppStrings.sortBy),
              const SizedBox(height: 4),
              for (final sort in IncidentSort.values)
                InkWell(
                  onTap: () => cubit.setSort(sort),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        AppRadioDot(selected: state.sort == sort),
                        const SizedBox(width: 14),
                        Text(sort.localizedLabel, style: t.bodyLarge),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SectionLabel(AppStrings.showStatus),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final filter in IncidentStatusFilter.values)
                    CategoryChip(
                      label: filter.localizedLabel,
                      selected: state.statusFilter == filter,
                      onTap: () => cubit.setStatusFilter(filter),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: AppStrings.done,
                showArrow: false,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
