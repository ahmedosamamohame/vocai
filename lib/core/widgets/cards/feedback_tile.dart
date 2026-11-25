import 'package:flutter/material.dart';

import '../../models/feedback_item.dart';
import '../../theme/app_colors.dart';
import '../../theme/sentiment_style.dart';
import '../animation/fade_slide_in.dart';
import '../animation/pressable.dart';
import '../chips/sentiment_chip.dart';
import 'card_decoration.dart';

class FeedbackTile extends StatelessWidget {
  const FeedbackTile({
    super.key,
    required this.item,
    required this.onTap,
    this.delay = Duration.zero,
  });

  final FeedbackItem item;
  final VoidCallback onTap;
  final Duration delay;

  String get _subtitle => [
    if (item.entityName.isNotEmpty) item.entityName,
    if (item.rating != null) '★' * item.rating!,
  ].join('  •  ');

  @override
  Widget build(BuildContext context) => FadeSlideIn(
    delay: delay,
    child: Pressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(radius: 24),
        child: Row(
          children: [
            _leadingIcon(),
            const SizedBox(width: 12),
            Expanded(child: _content()),
            if (item.date.isNotEmpty)
              Text(
                item.date,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _leadingIcon() => Container(
    width: 46,
    height: 46,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.bg,
    ),
    child: Icon(
      sentimentIcon(item.sentiment),
      color: sentimentColor(item.sentiment),
    ),
  );

  Widget _content() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        item.text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      if (_subtitle.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            _subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      const SizedBox(height: 6),
      Row(
        children: [
          SentimentChip(item.sentiment),
          if (item.category.isNotEmpty) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                item.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}
