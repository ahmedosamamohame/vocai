import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/problem.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/chips/color_tag.dart';
import '../../../../core/widgets/chips/priority_chip.dart';

class ProblemTags extends StatelessWidget {
  const ProblemTags({super.key, required this.problem});

  final Problem problem;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      PriorityChip(problem.priority),
      ColorTag(
        '${problem.count} ${context.tr('complaints_count')}',
        AppColors.primary,
      ),
      if (problem.openCount > 0)
        ColorTag(
          '${problem.openCount} ${context.tr('open_count')}',
          AppColors.warn,
        ),
    ],
  );
}
