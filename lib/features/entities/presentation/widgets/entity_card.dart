import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import 'entity_stat_cell.dart';

class EntityCard extends StatelessWidget {
  const EntityCard({
    super.key,
    required this.entity,
    required this.onTap,
    required this.onToggleActive,
  });

  final EntityItem entity;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleActive;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entity.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: entity.isActive
                            ? AppColors.ink
                            : AppColors.muted,
                      ),
                    ),
                    Text(
                      context.tr('x_t_${entity.type}'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(value: entity.isActive, onChanged: onToggleActive),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              EntityStatCell(
                label: context.tr('x_entity_feedback'),
                value: '${entity.feedbackCount}',
              ),
              EntityStatCell(
                label: context.tr('x_avg_rating'),
                value: entity.avgRating == null
                    ? '—'
                    : entity.avgRating!.toStringAsFixed(1),
              ),
              EntityStatCell(
                label: context.tr('negative'),
                value: '${entity.negativeCount}',
              ),
              const Icon(Icons.qr_code_2_rounded, color: AppColors.primary),
            ],
          ),
        ],
      ),
    ),
  );
}
