import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class FloatingNav extends StatelessWidget {
  const FloatingNav({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _icons = [
    Icons.home_rounded,
    Icons.forum_rounded,
    Icons.warning_amber_rounded,
    Icons.bar_chart_rounded,
    Icons.hub_rounded,
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: AppColors.dark,
      borderRadius: BorderRadius.circular(40),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (int i = 0; i < _icons.length; i++) _item(i)],
    ),
  );

  Widget _item(int i) {
    final selected = i == index;
    return GestureDetector(
      onTap: () => onChanged(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.lavenderCard : Colors.transparent,
        ),
        child: AnimatedScale(
          scale: selected ? 1.12 : 1,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          child: Icon(
            _icons[i],
            color: selected ? AppColors.dark : Colors.white70,
          ),
        ),
      ),
    );
  }
}
