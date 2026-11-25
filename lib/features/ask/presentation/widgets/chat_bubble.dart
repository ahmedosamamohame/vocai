import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/ask_source.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/widgets/cards/card_decoration.dart';
import '../cubit/chat_message.dart';
import 'source_tile.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.onSourceTap,
  });

  final ChatMessage message;
  final ValueChanged<AskSource> onSourceTap;

  @override
  Widget build(BuildContext context) {
    final background = message.mine ? AppColors.dark : Colors.white;
    final foreground = message.mine ? Colors.white : AppColors.ink;
    final hasError = message.error != null;
    final body = hasError ? errorMessage(context, message.error) : message.text;
    return Align(
      alignment: message.mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        decoration: cardDecoration(color: background, radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              body,
              style: TextStyle(
                color: hasError ? AppColors.bad : foreground,
                height: 1.6,
              ),
            ),
            if (message.sources.isNotEmpty) ..._sources(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _sources(BuildContext context) => [
    const SizedBox(height: 10),
    Text(
      context.tr('ask_sources'),
      style: const TextStyle(fontSize: 12, color: AppColors.muted),
    ),
    const SizedBox(height: 6),
    for (final source in message.sources)
      SourceTile(source: source, onTap: () => onSourceTap(source)),
  ];
}
