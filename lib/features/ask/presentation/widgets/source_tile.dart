import 'package:flutter/material.dart';

import '../../../../core/models/ask_source.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/sentiment_style.dart';

class SourceTile extends StatelessWidget {
  const SourceTile({super.key, required this.source, required this.onTap});

  final AskSource source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            sentimentIcon(source.sentiment),
            size: 18,
            color: sentimentColor(source.sentiment),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              source.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    ),
  );
}
