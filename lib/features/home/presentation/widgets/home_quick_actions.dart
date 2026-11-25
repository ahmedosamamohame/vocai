import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../ask/presentation/screens/open_ask_screen.dart';
import '../../../feedback/presentation/screens/customer_form_screen.dart';
import 'quick_action.dart';

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      QuickAction(
        delay: const Duration(milliseconds: 280),
        icon: Icons.add_rounded,
        label: context.en('new_feedback'),
        highlight: true,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const CustomerFormScreen())),
      ),
      const SizedBox(width: 10),
      QuickAction(
        delay: const Duration(milliseconds: 340),
        icon: Icons.forum_outlined,
        label: context.en('feedback'),
        onTap: () => onNavigate(1),
      ),
      const SizedBox(width: 10),
      QuickAction(
        delay: const Duration(milliseconds: 400),
        icon: Icons.warning_amber_rounded,
        label: context.en('problems'),
        onTap: () => onNavigate(2),
      ),
      const SizedBox(width: 10),
      QuickAction(
        delay: const Duration(milliseconds: 460),
        icon: Icons.auto_awesome_rounded,
        label: context.en('ask_short'),
        onTap: () => openAskScreen(context),
      ),
    ],
  );
}
