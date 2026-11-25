import 'package:flutter/material.dart';

import '../../../../core/models/feedback_item.dart';
import 'feedback_detail_screen.dart';

void openFeedbackDetail(BuildContext context, FeedbackItem item) =>
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => FeedbackDetailScreen(item: item)));
