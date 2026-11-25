import 'package:flutter/material.dart';

import '../../l10n/localization_context.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String confirmLabelKey,
  String? title,
  String? message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: title == null ? null : Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(context.tr('cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(context.tr(confirmLabelKey)),
        ),
      ],
    ),
  );
  return confirmed == true;
}
