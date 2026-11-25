import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';

class DetailMetaRow extends StatelessWidget {
  const DetailMetaRow({super.key, required this.labelKey, required this.value});

  final String labelKey, value;

  @override
  Widget build(BuildContext context) => value.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr(labelKey),
                style: const TextStyle(color: AppColors.muted),
              ),
              Flexible(
                child: Text(
                  context.tr(value),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
}
