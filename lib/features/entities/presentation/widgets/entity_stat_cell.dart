import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class EntityStatCell extends StatelessWidget {
  const EntityStatCell({super.key, required this.label, required this.value});

  final String label, value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
      ],
    ),
  );
}
