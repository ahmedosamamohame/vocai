import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.text, {super.key, this.padding = 40});

  final String text;
  final double padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(padding),
    child: Center(
      child: Text(text, style: const TextStyle(color: AppColors.muted)),
    ),
  );
}
