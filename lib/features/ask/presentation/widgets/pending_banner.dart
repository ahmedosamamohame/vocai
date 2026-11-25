import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cards/card_decoration.dart';

class PendingBanner extends StatelessWidget {
  const PendingBanner({
    super.key,
    required this.pending,
    required this.indexing,
    required this.onIndex,
  });

  final int pending;
  final bool indexing;
  final VoidCallback onIndex;

  @override
  Widget build(BuildContext context) => pending <= 0
      ? const SizedBox.shrink()
      : Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: cardDecoration(radius: 18),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.warn,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$pending ${context.tr('not_indexed')}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              indexing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: onIndex,
                      child: Text(context.tr('index_now')),
                    ),
            ],
          ),
        );
}
