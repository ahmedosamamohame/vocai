import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/widgets/cards/feedback_tile.dart';
import '../../../../core/widgets/layout/empty_message.dart';
import '../../../../core/widgets/layout/inline_loader.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../feedback/presentation/cubit/feedback_state.dart';
import '../../../feedback/presentation/screens/open_feedback_detail.dart';

class HomeRecentFeedback extends StatelessWidget {
  const HomeRecentFeedback({super.key});

  static const _visibleCount = 5;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FeedbackCubit, FeedbackState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading && state.items.isEmpty) {
            return const InlineLoader(padding: 30);
          }
          if (state.items.isEmpty) {
            return EmptyMessage(context.tr('empty'), padding: 30);
          }
          final recent = state.items.take(_visibleCount).toList();
          return Column(
            children: [
              for (final entry in recent.asMap().entries)
                FeedbackTile(
                  delay: Duration(milliseconds: 520 + entry.key * 60),
                  item: entry.value,
                  onTap: () => openFeedbackDetail(context, entry.value),
                ),
            ],
          );
        },
      );
}
