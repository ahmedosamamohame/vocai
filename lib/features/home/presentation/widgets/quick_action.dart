import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animation/fade_slide_in.dart';
import '../../../../core/widgets/animation/pressable.dart';
import '../../../../core/widgets/cards/card_decoration.dart';

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
    this.delay = Duration.zero,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;
  final Duration delay;

  @override
  Widget build(BuildContext context) => Expanded(
    child: FadeSlideIn(
      delay: delay,
      child: Pressable(
        onTap: onTap,
        child: Container(
          height: 84,
          decoration: cardDecoration(
            color: highlight ? AppColors.lavenderCard : Colors.white,
            radius: 22,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
