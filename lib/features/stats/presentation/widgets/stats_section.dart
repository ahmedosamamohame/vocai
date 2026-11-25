import 'package:flutter/material.dart';

import '../../../../core/widgets/cards/card_decoration.dart';
import '../../../../core/widgets/layout/section_title.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => children.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(title),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: cardDecoration(),
              child: Column(children: children),
            ),
          ],
        );
}
