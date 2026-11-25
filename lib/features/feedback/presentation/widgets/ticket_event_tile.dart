import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/ticket_event.dart';
import '../../../../core/theme/app_colors.dart';

class TicketEventTile extends StatelessWidget {
  const TicketEventTile({super.key, required this.event});

  final TicketEvent event;

  String _label(BuildContext context) {
    if (event.kind == 'status') {
      return '${context.tr(event.oldValue)} ← ${context.tr(event.newValue)}';
    }
    if (event.kind == 'assign') {
      return '${context.tr('x_assigned')}: ${event.newValue}';
    }
    return event.text;
  }

  String _caption(BuildContext context) {
    if (event.kind != 'note') return event.date;
    final visibility = context.tr(event.isPublic ? 'x_public' : 'x_internal');
    return '${event.date}  •  $visibility';
  }

  IconData get _icon {
    if (event.kind == 'status') return Icons.swap_horiz_rounded;
    if (event.kind == 'assign') return Icons.person_rounded;
    return event.isPublic ? Icons.public_rounded : Icons.lock_rounded;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(_icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_label(context), style: const TextStyle(height: 1.5)),
              Text(
                _caption(context),
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
