import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/cards/card_decoration.dart';

class TicketTrackCard extends StatelessWidget {
  const TicketTrackCard({
    super.key,
    required this.trackCode,
    required this.link,
  });

  final String trackCode, link;

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: link));
    showToast(context, context.tr('copied'));
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: cardDecoration(radius: 20),
    child: Row(
      children: [
        Expanded(
          child: Text(
            '${context.tr('x_track_code')}: $trackCode',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy_rounded, size: 20),
          onPressed: () => _copy(context),
        ),
      ],
    ),
  );
}
