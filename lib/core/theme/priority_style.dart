import 'package:flutter/material.dart';

import 'app_colors.dart';

Color priorityColor(String priority) => switch (priority) {
  'urgent' => AppColors.bad,
  'high' => AppColors.warn,
  'medium' => AppColors.primary,
  _ => AppColors.muted,
};
