import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/logic/briefing_cubit.dart';
import 'package:hold_short/features/incidents/presentation/widgets/briefing_info_tile.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-04 Scenario Briefing: sets context before decision-making.
class ScenarioBriefingScreen extends StatelessWidget {
  const ScenarioBriefingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<BriefingCubit, BriefingState>(
          builder: (context, state) {
            final incident = state.incident;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, AppSpacing.screen, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: AppStrings.back,
                        onPressed: () => context.pop(),
                        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.textPrimary),
                      ),
                      SectionLabel(AppStrings.incidentBriefing),
                    ],
                  ),
                ),
                Expanded(
                  child: incident == null
                      ? Center(
                          child: state.status == BriefingStatus.notFound
                              ? Text(AppStrings.incidentNotFound, style: t.body)
                              : const LoadingView(),
                        )
                      : _BriefingBody(incident: incident),
                ),
                if (incident != null)
                  BottomActionBar(
                    child: PrimaryButton(
                      label: state.hasProgress ? AppStrings.continueReplay : AppStrings.startReplay,
                      onPressed: () => context.push(
                        AppRoutes.replay(incident.id, resume: state.hasProgress),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BriefingBody extends StatelessWidget {
  const _BriefingBody({required this.incident});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final moment = AppStrings.momentLabel(incident.momentTitle);

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 24),
      children: [
        Text(incident.name, style: t.display.copyWith(fontSize: 30)),
        const SizedBox(height: 4),
        Text(incident.locationAndYear, style: t.bodyLarge.copyWith(color: p.textSecondary)),
        const SizedBox(height: 20),
        AppCard(
          color: p.elevated,
          radius: 20,
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(moment),
                    const SizedBox(height: 8),
                    Text(incident.momentSummary, style: t.sectionTitle),
                  ],
                ),
              ),
              const SizedBox(
                width: 120,
                child: FlightPathIllustration(height: 64, showBaseline: false, planeSize: 22),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _tileRow(
          BriefingInfoTile(label: AppStrings.aircraft, value: incident.aircraft),
          BriefingInfoTile(label: AppStrings.eventCategory, value: incident.eventCategory),
        ),
        const SizedBox(height: 12),
        _tileRow(
          BriefingInfoTile(label: AppStrings.location, value: incident.region),
          BriefingInfoTile(label: AppStrings.weatherConditions, value: incident.weather),
        ),
        const SizedBox(height: 12),
        _tileRow(
          BriefingInfoTile(
            label: AppStrings.estimatedDuration,
            value: '${incident.durationMinutes} ${AppStrings.minutesShort}',
          ),
          BriefingInfoTile(
            label: AppStrings.difficulty,
            value: AppStrings.incidentDifficultyLabel(incident.difficulty.name),
            valueColor: p.amberText,
          ),
        ),
        const SizedBox(height: 20),
        AppCard(
          color: p.elevated,
          radius: 20,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(AppStrings.yourRole),
              const SizedBox(height: 8),
              Text(AppStrings.actingAs(incident.role), style: t.heading),
              const SizedBox(height: 6),
              Text(incident.roleTask, style: t.body.copyWith(color: p.textSecondary)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(AppStrings.situation, style: t.cardTitle),
        const SizedBox(height: 12),
        Text(incident.situation, style: t.bodyLarge.copyWith(height: 1.55)),
        const SizedBox(height: 20),
        Text(
          incident.briefingNote,
          style: t.bodyLarge.copyWith(color: p.textSecondary, height: 1.55),
        ),
      ],
    );
  }

  Widget _tileRow(Widget left, Widget right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 12),
          Expanded(child: right),
        ],
      ),
    );
  }
}
