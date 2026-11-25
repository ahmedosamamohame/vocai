import 'package:flutter/material.dart';

import 'app_colors.dart';

Color sentimentColor(String sentiment) => switch (sentiment) {
  'positive' => AppColors.good,
  'negative' => AppColors.bad,
  'neutral' => AppColors.warn,
  _ => AppColors.muted,
};

IconData sentimentIcon(String sentiment) => switch (sentiment) {
  'positive' => Icons.sentiment_satisfied_alt_rounded,
  'negative' => Icons.sentiment_dissatisfied_rounded,
  'neutral' => Icons.sentiment_neutral_rounded,
  _ => Icons.hourglass_top_rounded,
};
