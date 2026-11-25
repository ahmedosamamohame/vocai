import 'package:flutter/material.dart';

import '../../../../core/models/faq_item.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/card_decoration.dart';

class FaqCard extends StatelessWidget {
  const FaqCard({super.key, required this.faq});

  final FaqItem faq;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: cardDecoration(radius: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          faq.question,
          style: const TextStyle(fontWeight: FontWeight.w800, height: 1.5),
        ),
        const SizedBox(height: 8),
        Text(
          faq.answer,
          style: const TextStyle(height: 1.6, color: AppColors.muted),
        ),
      ],
    ),
  );
}
