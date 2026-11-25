import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/problem.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../../core/widgets/layout/inline_loader.dart';
import '../../../../core/widgets/layout/screen_title.dart';
import '../cubit/problems_cubit.dart';
import '../widgets/problem_card.dart';

class ProblemsScreen extends StatefulWidget {
  const ProblemsScreen({super.key});

  @override
  State<ProblemsScreen> createState() => _ProblemsScreenState();
}

class _ProblemsScreenState extends State<ProblemsScreen> {
  bool _busy = false;

  Future<void> _rebuild() async {
    setState(() => _busy = true);
    try {
      await context.read<ProblemsCubit>().rebuild();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _body(BuildContext context, LoadState<List<Problem>> state) {
    final problems = state.data ?? const <Problem>[];
    if (state.data == null && state.status == LoadStatus.loading) {
      return const InlineLoader();
    }
    if (state.data == null && state.status == LoadStatus.error) {
      return SizedBox(
        height: 240,
        child: ErrorBox(
          error: state.error,
          onRetry: () => context.read<ProblemsCubit>().load(),
        ),
      );
    }
    if (problems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(30),
        child: Text(
          context.tr('problems_empty'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.6),
        ),
      );
    }
    return Column(
      children: [
        for (int i = 0; i < problems.length; i++)
          ProblemCard(rank: i + 1, problem: problems[i]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: BlocBuilder<ProblemsCubit, LoadState<List<Problem>>>(
      builder: (context, state) => RefreshIndicator(
        onRefresh: () => context.read<ProblemsCubit>().load(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
          children: [
            ScreenTitle(context.tr('problems')),
            const SizedBox(height: 16),
            PrimaryButton(
              label: context.tr('rebuild_problems'),
              loading: _busy,
              onTap: _rebuild,
            ),
            const SizedBox(height: 16),
            _body(context, state),
          ],
        ),
      ),
    ),
  );
}
