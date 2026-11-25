import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/entity_item.dart';
import '../../models/manager_draft.dart';
import '../widgets/entity_checklist.dart';

Future<ManagerDraft?> showAddManagerDialog(
  BuildContext context, {
  required List<EntityItem> entities,
}) async {
  final email = TextEditingController();
  final password = TextEditingController();
  final picked = <int>{};
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(context.tr('x_add_manager')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(hintText: context.tr('email')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: password,
                obscureText: true,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(hintText: context.tr('password')),
              ),
              const SizedBox(height: 14),
              EntityChecklist(
                entities: entities,
                picked: picked,
                onToggle: (id, selected) => setDialogState(
                  () => selected ? picked.add(id) : picked.remove(id),
                ),
              ),
            ],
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
  final emailValue = email.text.trim();
  final passwordValue = password.text;
  email.dispose();
  password.dispose();
  if (confirmed != true || emailValue.isEmpty || passwordValue.isEmpty) {
    return null;
  }
  return ManagerDraft(
    email: emailValue,
    password: passwordValue,
    entityIds: picked.toList(),
  );
}
