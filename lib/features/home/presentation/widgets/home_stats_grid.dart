import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/stats.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/widgets/cards/stat_card.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../stats/presentation/cubit/stats_cubit.dart';

class HomeStatsGrid extends StatelessWidget {
  const HomeStatsGrid({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<StatsCubit, LoadState<Stats>>(
        builder: (context, state) {
          if (state.data == null && state.status == LoadStatus.error) {
            return SizedBox(
              height: 200,
              child: ErrorBox(
                error: state.error,
                onRetry: () => context.read<StatsCubit>().load(),
              ),
            );
          }
          final stats = state.data ?? Stats.empty();
          final unit = context.en('unit_items');
          final avg = stats.avg;
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      delay: const Duration(milliseconds: 0),
                      icon: Icons.forum_rounded,
                      label: context.en('total'),
                      value: '${stats.total}',
                      unit: unit,
                      percent: stats.total == 0 ? 0 : 1,
                      highlight: true,
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      delay: const Duration(milliseconds: 70),
                      icon: Icons.sentiment_satisfied_alt_rounded,
                      label: context.en('positive'),
                      value: '${stats.positive}',
                      unit: unit,
                      percent: stats.share(stats.positive),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      delay: const Duration(milliseconds: 140),
                      icon: Icons.sentiment_dissatisfied_rounded,
                      label: context.en('negative'),
                      value: '${stats.negative}',
                      unit: unit,
                      percent: stats.share(stats.negative),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      delay: const Duration(milliseconds: 210),
                      icon: Icons.speed_rounded,
                      label: context.en('avg_score'),
                      value: avg == null ? '—' : '${avg.round()}',
                      unit: context.en('unit_score'),
                      percent: avg == null
                          ? 0
                          : ((avg + 100) / 200).clamp(0.0, 1.0),
                      onTap: () => onNavigate(3),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
}
