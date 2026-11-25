import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/state/load_status.dart';
import '../../../../core/widgets/cards/feedback_tile.dart';
import '../../../../core/widgets/chips/choice_chip_row.dart';
import '../../../../core/widgets/layout/empty_message.dart';
import '../../../../core/widgets/layout/error_box.dart';
import '../../../../core/widgets/layout/inline_loader.dart';
import '../../../../core/widgets/layout/screen_title.dart';
import '../cubit/feedback_cubit.dart';
import '../cubit/feedback_state.dart';
import 'open_feedback_detail.dart';

class FeedbackListScreen extends StatelessWidget {
  const FeedbackListScreen({super.key});

  static const _sentimentFilters = ['all', 'positive', 'neutral', 'negative'];
  static const _priorityFilters = ['all', 'urgent', 'high', 'medium', 'low'];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: BlocBuilder<FeedbackCubit, FeedbackState>(
      builder: (context, state) {
        final cubit = context.read<FeedbackCubit>();
        final visible = state.visible;
        return RefreshIndicator(
          onRefresh: () => cubit.load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
            children: [
              ScreenTitle(context.tr('feedback')),
              const SizedBox(height: 16),
              TextField(
                onChanged: cubit.setQuery,
                decoration: InputDecoration(
                  hintText: context.tr('search'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              ChoiceChipRow(
                values: _sentimentFilters,
                selected: state.sentiment,
                onSelected: cubit.setSentiment,
              ),
              const SizedBox(height: 8),
              ChoiceChipRow(
                values: _priorityFilters,
                selected: state.priority,
                onSelected: cubit.setPriority,
              ),
              const SizedBox(height: 14),
              if (state.status == LoadStatus.loading && state.items.isEmpty)
                const InlineLoader()
              else if (state.status == LoadStatus.error && state.items.isEmpty)
                SizedBox(
                  height: 260,
                  child: ErrorBox(error: state.error, onRetry: cubit.load),
                )
              else if (visible.isEmpty)
                EmptyMessage(context.tr('empty'))
              else
                for (final item in visible)
                  FeedbackTile(
                    item: item,
                    onTap: () => openFeedbackDetail(context, item),
                  ),
            ],
          ),
        );
      },
    ),
  );
}
