import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../models/entity_draft.dart';
import '../../models/entity_types.dart';

Future<EntityDraft?> showAddEntityDialog(BuildContext context) async {
  final name = TextEditingController();
  var type = 'branch';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(context.tr('x_add_entity')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                hintText: context.tr('x_entity_name'),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: type,
              items: [
                for (final t in entityTypes)
                  DropdownMenuItem(value: t, child: Text(context.tr('x_t_$t'))),
              ],
              onChanged: (value) =>
                  setDialogState(() => type = value ?? 'branch'),
            ),
          ],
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
  final trimmedName = name.text.trim();
  name.dispose();
  if (confirmed != true || trimmedName.isEmpty) return null;
  return EntityDraft(name: trimmedName, type: type);
}
