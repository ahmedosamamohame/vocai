import 'package:flutter/material.dart';

import '../../l10n/localization_context.dart';
import '../../theme/sentiment_style.dart';
import 'color_tag.dart';

class SentimentChip extends StatelessWidget {
  const SentimentChip(this.sentiment, {super.key});

  final String sentiment;

  @override
  Widget build(BuildContext context) =>
      ColorTag(context.tr(sentiment), sentimentColor(sentiment));
}
