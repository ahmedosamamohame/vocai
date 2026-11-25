import 'package:flutter/material.dart';

import '../../../../core/models/problem.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/priority_style.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../screens/problem_detail_screen.dart';
import 'problem_tags.dart';

class ProblemCard extends StatelessWidget {
  const ProblemCard({super.key, required this.rank, required this.problem});

  final int rank;
  final Problem problem;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProblemDetailScreen(problem: problem)),
    ),
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rankBadge(),
          const SizedBox(width: 12),
          Expanded(child: _content(context)),
        ],
      ),
    ),
  );

  Widget _rankBadge() {
    final color = priorityColor(problem.priority);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: .14),
      ),
      alignment: Alignment.center,
      child: Text(
        '$rank',
        style: TextStyle(fontWeight: FontWeight.w800, color: color),
      ),
    );
  }

  Widget _content(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        problem.title,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
      if (problem.summary.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          problem.summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
      const SizedBox(height: 10),
      ProblemTags(problem: problem),
    ],
  );
}
