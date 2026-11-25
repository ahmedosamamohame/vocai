import 'package:flutter/material.dart';

import '../../l10n/localization_context.dart';
import '../../theme/app_colors.dart';

class ChoiceChipRow extends StatelessWidget {
  const ChoiceChipRow({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final value in values)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(context.tr(value)),
              selected: selected == value,
              showCheckmark: false,
              selectedColor: AppColors.lavenderCard,
              backgroundColor: Colors.white,
              side: BorderSide.none,
              onSelected: (_) => onSelected(value),
            ),
          ),
      ],
    ),
  );
}
