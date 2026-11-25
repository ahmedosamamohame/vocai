import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/toast.dart';

class KeyRow extends StatelessWidget {
  const KeyRow({
    super.key,
    required this.label,
    required this.value,
    this.secret = false,
    this.revealed = false,
    this.onToggleReveal,
  });

  final String label, value;
  final bool secret, revealed;
  final VoidCallback? onToggleReveal;

  String get _display {
    if (value.isEmpty) return '—';
    if (!secret || revealed) return value;
    return value.length > 4
        ? '••••••••${value.substring(value.length - 4)}'
        : '••••';
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: value));
    showToast(context, context.tr('copied'));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(
                _display,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (secret)
          IconButton(
            tooltip: context.tr(revealed ? 'hide' : 'show'),
            icon: Icon(
              revealed
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              size: 20,
            ),
            onPressed: onToggleReveal,
          ),
        IconButton(
          icon: const Icon(Icons.copy_rounded, size: 20),
          onPressed: value.isEmpty ? null : () => _copy(context),
        ),
      ],
    ),
  );
}
