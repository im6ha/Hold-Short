import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/home/logic/home_cubit.dart';
import 'package:hold_short/features/home/presentation/widgets/continue_learning_card.dart';
import 'package:hold_short/features/home/presentation/widgets/explore_tile.dart';
import 'package:hold_short/features/home/presentation/widgets/home_featured_card.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// UI-02 Home: one-tap access to the main loops.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        switch (state.status) {
          case HomeStatus.loading:
            return const LoadingView();
          case HomeStatus.failure:
            return ErrorView(
              message: state.errorMessage,
              onRetry: () => context.read<HomeCubit>().load(),
            );
          case HomeStatus.loaded:
            return _HomeContent(state: state);
        }
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final nickname = context.select((AuthCubit auth) => auth.state.user?.nickname);
    final greeting = (nickname == null || nickname.trim().isEmpty)
        ? AppStrings.welcomeBack
        : AppStrings.welcomeBackTo(nickname);
    final continueEntry = state.continueEntry;
    final featured = state.featuredEntry;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.appNameUpper,
                style: t.screenTitle.copyWith(fontSize: 24, letterSpacing: 0.4),
              ),
            ),
            IconButton(
              tooltip: AppStrings.settingsTooltip,
              onPressed: () => context.push(AppRoutes.settings),
              icon: Icon(Icons.settings_outlined, color: p.textSecondary),
            ),
          ],
        ),
        Text(greeting, style: t.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 20),
        if (continueEntry != null) ...[
          ContinueLearningCard(
            entry: continueEntry,
            onContinue: () => context.push(
              AppRoutes.replay(continueEntry.incident.id, resume: true),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (featured != null) ...[
          HomeFeaturedCard(
            incident: featured.incident,
            onTap: () => context.push(AppRoutes.incident(featured.incident.id)),
          ),
          const SizedBox(height: 24),
        ],
        Text(AppStrings.explore, style: t.heading),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ExploreTile(
                icon: Icons.slow_motion_video_outlined,
                label: AppStrings.incidentReplays,
                onTap: () => context.go(AppRoutes.incidents),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ExploreTile(
                icon: Icons.headphones_outlined,
                label: AppStrings.atcAcademy,
                onTap: () => context.go(AppRoutes.academy),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(),
        InkWell(
          onTap: () => context.push(AppRoutes.pro),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                TagPill(label: AppStrings.pro, color: p.amberText),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.isPro ? AppStrings.proActiveRow : AppStrings.exploreProRow,
                    style: t.small,
                  ),
                ),
                Icon(Icons.chevron_right, size: 22, color: p.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
