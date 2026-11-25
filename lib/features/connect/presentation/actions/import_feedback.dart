import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/error_message.dart';
import '../../../feedback/data/feedback_repository.dart';

Future<String?> _askForCsv(BuildContext context) async {
  final controller = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.tr('x_import_csv')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('x_import_hint'),
              style: const TextStyle(fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              minLines: 6,
              maxLines: 10,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                hintText: 'text,type,rating,entity',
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
          child: Text(context.tr('x_import')),
        ),
      ],
    ),
  );
  final csv = controller.text;
  controller.dispose();
  if (confirmed != true || csv.trim().isEmpty) return null;
  return csv;
}

String _summary(BuildContext context, Map result) {
  final unknown = result['unknown_entities'] is List
      ? (result['unknown_entities'] as List).join('، ')
      : '';
  final imported = '${context.tr('x_imported')}: ${result['imported']}';
  final duplicates =
      '${context.tr('x_duplicates')}: ${result['skipped_duplicates']}';
  final unknownLine = unknown.isEmpty
      ? ''
      : '\n${context.tr('x_unknown_entities')}: $unknown';
  return '$imported  |  $duplicates$unknownLine';
}

Future<void> importFeedback(BuildContext context) async {
  final repo = context.read<FeedbackRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final fallbackError = errorMessage(context, null);
  final csv = await _askForCsv(context);
  if (csv == null) return;
  try {
    final response = await repo.importCsv(csv);
    if (response is! Map) return;
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(_summary(context, response)),
        duration: const Duration(seconds: 6),
      ),
    );
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.detail ?? fallbackError)));
  }
}
