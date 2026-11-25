import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import 'key_row.dart';
import 'public_qr_code.dart';
import 'section_card.dart';

class IntegrationCard extends StatelessWidget {
  const IntegrationCard({
    super.key,
    required this.publicKey,
    required this.apiKey,
    required this.formLink,
    required this.apiKeyRevealed,
    required this.busy,
    required this.onToggleApiKey,
    required this.onRotatePublicKey,
    required this.onRotateApiKey,
  });

  final String publicKey, apiKey, formLink;
  final bool apiKeyRevealed, busy;
  final VoidCallback onToggleApiKey, onRotatePublicKey, onRotateApiKey;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.tr('integration'),
    children: [
      KeyRow(label: context.tr('public_key'), value: publicKey),
      KeyRow(label: context.tr('form_link'), value: formLink),
      if (publicKey.isNotEmpty) PublicQrCode(data: formLink),
      KeyRow(
        label: context.tr('api_key'),
        value: apiKey,
        secret: true,
        revealed: apiKeyRevealed,
        onToggleReveal: onToggleApiKey,
      ),
      OutlinedButton(
        onPressed: busy ? null : onRotatePublicKey,
        child: Text(context.tr('rotate_key')),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: busy ? null : onRotateApiKey,
        child: Text(context.tr('rotate_api_key')),
      ),
    ],
  );
}
