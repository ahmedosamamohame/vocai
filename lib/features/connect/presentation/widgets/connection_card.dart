import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import 'section_card.dart';

class ConnectionCard extends StatelessWidget {
  const ConnectionCard({
    super.key,
    required this.url,
    required this.connected,
    required this.busy,
    required this.onCheck,
  });

  final TextEditingController url;
  final bool? connected;
  final bool busy;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.tr('connection'),
    children: [
      TextField(
        controller: url,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(hintText: context.tr('server_url')),
      ),
      const SizedBox(height: 12),
      if (connected != null) _status(context, connected!),
      PrimaryButton(
        label: context.tr('save_check'),
        onTap: onCheck,
        loading: busy,
      ),
    ],
  );

  Widget _status(BuildContext context, bool isConnected) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(
          isConnected ? Icons.check_circle_rounded : Icons.error_rounded,
          color: isConnected ? AppColors.good : AppColors.bad,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(context.tr(isConnected ? 'connected' : 'disconnected')),
      ],
    ),
  );
}
