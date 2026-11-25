import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import 'section_card.dart';

class BusinessCard extends StatelessWidget {
  const BusinessCard({
    super.key,
    required this.name,
    required this.industry,
    required this.categories,
    required this.telegram,
    required this.busy,
    required this.onSuggest,
    required this.onSave,
  });

  final TextEditingController name, industry, categories, telegram;
  final bool busy;
  final VoidCallback onSuggest, onSave;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.tr('my_business'),
    children: [
      TextField(
        controller: name,
        decoration: InputDecoration(hintText: context.tr('business_name')),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: industry,
        decoration: InputDecoration(hintText: context.tr('industry')),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: categories,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(hintText: context.tr('categories_hint')),
      ),
      TextButton.icon(
        onPressed: busy ? null : onSuggest,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: Text(context.tr('suggest_cats')),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: telegram,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          hintText: context.tr('telegram_chat_id'),
          helperText: context.tr('telegram_hint'),
        ),
      ),
      const SizedBox(height: 10),
      PrimaryButton(label: context.tr('save'), onTap: onSave, loading: busy),
    ],
  );
}
