import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../models/team_member.dart';
import '../widgets/entity_checklist.dart';

Future<List<int>?> showEditAccessDialog(
  BuildContext context, {
  required TeamMember member,
  required List<EntityItem> entities,
}) async {
  final picked = {...member.entityIds};
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(member.email, style: const TextStyle(fontSize: 16)),
        content: SingleChildScrollView(
          child: EntityChecklist(
            entities: entities,
            picked: picked,
            onToggle: (id, selected) => setDialogState(
              () => selected ? picked.add(id) : picked.remove(id),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('save')),
          ),
        ],
      ),
    ),
  );
  return confirmed == true ? picked.toList() : null;
}
