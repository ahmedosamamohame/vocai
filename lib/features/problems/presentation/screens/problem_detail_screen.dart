import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/feedback_item.dart';
import '../../../../core/models/problem.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../../../../core/widgets/cards/feedback_tile.dart';
import '../../../../core/widgets/layout/inline_loader.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../feedback/presentation/cubit/feedback_state.dart';
import '../../../feedback/presentation/screens/open_feedback_detail.dart';
import '../../data/problems_repository.dart';
import '../widgets/problem_tags.dart';

class ProblemDetailScreen extends StatefulWidget {
  const ProblemDetailScreen({super.key, required this.problem});

  final Problem problem;

  @override
  State<ProblemDetailScreen> createState() => _ProblemDetailScreenState();
}

class _ProblemDetailScreenState extends State<ProblemDetailScreen> {
  late final Future<List<FeedbackItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadFeedback();
  }

  Future<List<FeedbackItem>> _loadFeedback() async {
    final problemId = int.tryParse(widget.problem.id) ?? 0;
    return context.read<ProblemsRepository>().feedbackFor(problemId);
  }

  Widget _header(Problem problem) => Container(
    padding: const EdgeInsets.all(20),
    decoration: cardDecoration(color: AppColors.lavenderCard),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          problem.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        if (problem.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(problem.summary, style: const TextStyle(height: 1.6)),
        ],
        const SizedBox(height: 12),
        ProblemTags(problem: problem),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final problem = widget.problem;
    return Scaffold(
      appBar: TitledAppBar(title: context.tr('problems')),
      body: BlocBuilder<FeedbackCubit, FeedbackState>(
        builder: (context, state) {
          final ids = problem.feedbackIds.toSet();
          final fromCubit = state.items
              .where((e) => ids.contains(e.id))
              .toList();
          return FutureBuilder<List<FeedbackItem>>(
            future: _future,
            builder: (context, snapshot) {
              final live = {for (final e in state.items) e.id: e};
              final fetched = snapshot.data;
              final items = fetched == null
                  ? fromCubit
                  : [for (final e in fetched) live[e.id] ?? e];
              final loading = snapshot.connectionState != ConnectionState.done;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  _header(problem),
                  SectionTitle(context.tr('problem_feedback')),
                  if (loading && items.isEmpty) const InlineLoader(padding: 24),
                  for (final item in items)
                    FeedbackTile(
                      item: item,
                      onTap: () => openFeedbackDetail(context, item),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
