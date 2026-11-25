import 'package:flutter/material.dart';

import '../../../../core/models/aspect_stat.dart';
import '../../../../core/theme/app_colors.dart';

class AspectBar extends StatelessWidget {
  const AspectBar({super.key, required this.aspect});

  final AspectStat aspect;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              aspect.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${aspect.total}',
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                if (aspect.positive > 0)
                  Expanded(
                    flex: aspect.positive,
                    child: Container(color: AppColors.good),
                  ),
                if (aspect.neutral > 0)
                  Expanded(
                    flex: aspect.neutral,
                    child: Container(color: AppColors.warn),
                  ),
                if (aspect.negative > 0)
                  Expanded(
                    flex: aspect.negative,
                    child: Container(color: AppColors.bad),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
