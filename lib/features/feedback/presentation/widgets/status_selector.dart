import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';

class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.statuses,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final List<String> statuses;
  final String selected;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final status in statuses)
        ChoiceChip(
          label: Text(context.tr(status)),
          selected: selected == status,
          showCheckmark: false,
          selectedColor: AppColors.lavenderCard,
          backgroundColor: Colors.white,
          side: BorderSide.none,
          onSelected: enabled ? (_) => onSelected(status) : null,
        ),
    ],
  );
}
