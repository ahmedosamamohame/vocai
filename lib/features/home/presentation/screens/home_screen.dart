import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../stats/presentation/cubit/stats_cubit.dart';
import '../widgets/home_header.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_recent_feedback.dart';
import '../widgets/home_stats_grid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  Future<void> _refresh(BuildContext context) async {
    context.read<FeedbackCubit>().load();
    await context.read<StatsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthCubit>().state.name;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
          children: [
            HomeHeader(name: name),
            const SizedBox(height: 20),
            HomeStatsGrid(onNavigate: onNavigate),
            SectionTitle(context.tr('quick_actions')),
            HomeQuickActions(onNavigate: onNavigate),
            SectionTitle(
              context.tr('recent'),
              action: context.tr('view_all'),
              onAction: () => onNavigate(1),
            ),
            const HomeRecentFeedback(),
          ],
        ),
      ),
    );
  }
}
