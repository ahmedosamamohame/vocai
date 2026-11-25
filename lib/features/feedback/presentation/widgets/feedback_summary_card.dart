import 'package:flutter/material.dart';

import '../../../../core/models/feedback_item.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../../../../core/widgets/chips/priority_chip.dart';
import '../../../../core/widgets/chips/sentiment_chip.dart';

class FeedbackSummaryCard extends StatelessWidget {
  const FeedbackSummaryCard({super.key, required this.item});

  final FeedbackItem item;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: cardDecoration(color: AppColors.lavenderCard),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SentimentChip(item.sentiment),
            PriorityChip(item.priority),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          item.text,
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
