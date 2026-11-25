import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/stats.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/stat_card.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../../core/widgets/layout/screen_title.dart';
import '../cubit/stats_cubit.dart';
import '../widgets/aspect_bar.dart';
import '../widgets/count_bars.dart';
import '../widgets/stat_bar.dart';
import '../widgets/stats_section.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: BlocBuilder<StatsCubit, LoadState<Stats>>(
      builder: (context, state) {
        final stats = state.data;
        if (stats == null) {
          return state.status == LoadStatus.error
              ? ErrorBox(
                  error: state.error,
                  onRetry: () => context.read<StatsCubit>().load(),
                )
              : const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () => context.read<StatsCubit>().load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
            children: [
              ScreenTitle(context.tr('stats')),
              const SizedBox(height: 16),
              _summaryCards(context, stats),
              StatsSection(
                title: context.tr('by_sentiment'),
                children: [
                  StatBar(
                    label: context.tr('positive'),
                    value: stats.positive,
                    fraction: stats.share(stats.positive),
                    color: AppColors.good,
                  ),
                  StatBar(
                    label: context.tr('neutral'),
                    value: stats.neutral,
                    fraction: stats.share(stats.neutral),
                    color: AppColors.warn,
                  ),
                  StatBar(
                    label: context.tr('negative'),
                    value: stats.negative,
                    fraction: stats.share(stats.negative),
                    color: AppColors.bad,
                  ),
                ],
              ),
              StatsSection(
                title: context.tr('top_aspects'),
                children: [
                  for (final aspect in stats.topAspects)
                    AspectBar(aspect: aspect),
                ],
              ),
              StatsSection(
                title: context.tr('top_brands'),
                children: buildCountBars(
                  context,
                  stats.topBrands,
                  AppColors.warn,
                ),
              ),
              StatsSection(
                title: context.tr('priority'),
                children: buildCountBars(
                  context,
                  stats.byPriority,
                  AppColors.warn,
                ),
              ),
              StatsSection(
                title: context.tr('by_topic'),
                children: buildCountBars(
                  context,
                  stats.byCategory,
                  AppColors.primary,
                ),
              ),
              StatsSection(
                title: context.tr('status'),
                children: buildCountBars(
                  context,
                  stats.byStatus,
                  AppColors.muted,
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _summaryCards(BuildContext context, Stats stats) {
    final avg = stats.avg;
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.forum_rounded,
            label: context.en('total'),
            value: '${stats.total}',
            unit: context.en('unit_items'),
            highlight: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: Icons.speed_rounded,
            label: context.en('avg_score'),
            value: avg == null ? '—' : '${avg.round()}',
            unit: context.en('unit_score'),
            percent: avg == null ? 0 : ((avg + 100) / 200).clamp(0.0, 1.0),
          ),
        ),
      ],
    );
  }
}
