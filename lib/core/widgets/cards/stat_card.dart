import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../animation/fade_slide_in.dart';
import '../animation/pressable.dart';
import 'card_decoration.dart';
import 'ring_painter.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.percent,
    this.highlight = false,
    this.onTap,
    this.delay = Duration.zero,
  });

  final IconData icon;
  final String label, value;
  final String? unit;
  final double? percent;
  final bool highlight;
  final VoidCallback? onTap;
  final Duration delay;

  @override
  Widget build(BuildContext context) => FadeSlideIn(
    delay: delay,
    child: Pressable(
      onTap: onTap,
      child: Container(
        height: 152,
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(
          color: highlight ? AppColors.lavenderCard : Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _iconBadge(),
                if (percent != null) _progressRing(percent!),
              ],
            ),
            const Spacer(),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 2),
            _valueRow(),
          ],
        ),
      ),
    ),
  );

  Widget _iconBadge() => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: highlight ? Colors.white.withValues(alpha: .6) : AppColors.bg,
    ),
    child: Icon(icon, size: 20),
  );

  Widget _progressRing(double value) => SizedBox(
    width: 44,
    height: 44,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) =>
          CustomPaint(painter: RingPainter(progress), child: child),
      child: Center(
        child: Text(
          '${(value * 100).round()}%',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );

  Widget _valueRow() => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
      ),
      if (unit != null)
        Text(
          ' $unit',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
    ],
  );
}
