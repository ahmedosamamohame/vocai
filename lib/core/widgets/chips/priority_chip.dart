import 'package:flutter/material.dart';

import '../../l10n/localization_context.dart';
import '../../theme/priority_style.dart';
import 'color_tag.dart';

class PriorityChip extends StatelessWidget {
  const PriorityChip(this.priority, {super.key});

  final String priority;

  @override
  Widget build(BuildContext context) => priority.isEmpty
      ? const SizedBox.shrink()
      : ColorTag(context.tr(priority), priorityColor(priority));
}
