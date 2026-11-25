import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../../../core/theme/app_colors.dart';

class EntityChecklist extends StatelessWidget {
  const EntityChecklist({
    super.key,
    required this.entities,
    required this.picked,
    required this.onToggle,
  });

  final List<EntityItem> entities;
  final Set<int> picked;
  final void Function(int id, bool selected) onToggle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.tr('x_pick_entities'),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      if (entities.isEmpty)
        Text(
          context.tr('x_no_entities'),
          style: const TextStyle(color: AppColors.muted),
        ),
      for (final entity in entities)
        CheckboxListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          value: picked.contains(entity.id),
          title: Text(entity.name),
          subtitle: Text(
            context.tr('x_t_${entity.type}'),
            style: const TextStyle(fontSize: 11),
          ),
          onChanged: (value) => onToggle(entity.id, value == true),
        ),
    ],
  );
}
