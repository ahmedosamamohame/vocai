import 'package:flutter/material.dart';

import '../../../../core/l10n/localization_context.dart';
import 'stat_bar.dart';

List<Widget> buildCountBars(
  BuildContext context,
  Map<String, int> counts,
  Color color,
) {
  final entries = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final top = entries.isEmpty
      ? 1
      : (entries.first.value < 1 ? 1 : entries.first.value);
  return [
    for (final entry in entries.take(8))
      StatBar(
        label: context.tr(entry.key),
        value: entry.value,
        fraction: entry.value / top,
        color: color,
      ),
  ];
}
