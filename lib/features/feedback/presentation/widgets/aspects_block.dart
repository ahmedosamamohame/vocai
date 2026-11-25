import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/feedback_item.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sentiment_style.dart';
import '../../../../core/widgets/chips/color_pill.dart';
import '../../../../core/widgets/layout/section_title.dart';

class AspectsBlock extends StatelessWidget {
  const AspectsBlock({super.key, required this.item});

  final FeedbackItem item;

  @override
  Widget build(BuildContext context) {
    if (item.aspects.isEmpty && item.brands.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.aspects.isNotEmpty) ...[
          SectionTitle(context.tr('aspects')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final aspect in item.aspects)
                ColorPill(aspect.name, sentimentColor(aspect.sentiment)),
            ],
          ),
        ],
        if (item.brands.isNotEmpty) ...[
          SectionTitle(context.tr('brands')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final brand in item.brands)
                ColorPill(brand, AppColors.primary),
            ],
          ),
        ],
      ],
    );
  }
}
