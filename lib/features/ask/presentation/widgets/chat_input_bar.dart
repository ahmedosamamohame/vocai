import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/widgets/buttons/circle_button.dart';

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.busy,
    required this.onSend,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 3,
              maxLength: 500,
              textInputAction: TextInputAction.send,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: context.tr('ask_hint'),
                counterText: '',
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleButton(
            icon: Icons.arrow_upward_rounded,
            size: 52,
            onTap: busy ? null : onSend,
          ),
        ],
      ),
    ),
  );
}
