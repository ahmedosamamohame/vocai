import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../../../../core/widgets/layout/section_title.dart';

class DetailTextBlock extends StatelessWidget {
  const DetailTextBlock({
    super.key,
    required this.title,
    required this.text,
    this.copyable = false,
  });

  final String title, text;
  final bool copyable;

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: text));
    showToast(context, context.tr('copied'));
  }

  @override
  Widget build(BuildContext context) => text.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(title),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: const TextStyle(height: 1.6)),
                  if (copyable)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () => _copy(context),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(context.tr('copy')),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
}
