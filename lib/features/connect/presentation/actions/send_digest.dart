import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/error_message.dart';
import '../../data/tenant_repository.dart';

Future<void> sendDigest(BuildContext context) async {
  final repo = context.read<TenantRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final fallbackError = errorMessage(context, null);
  try {
    final response = await repo.sendDigest();
    final sent = response is Map && response['sent'] == true;
    final text = response is Map ? '${response['text'] ?? ''}' : '';
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr(sent ? 'x_digest_sent' : 'x_digest_preview')),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('x_close')),
          ),
        ],
      ),
    );
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.detail ?? fallbackError)));
  }
}
