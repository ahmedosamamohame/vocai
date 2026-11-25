import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/feedback_item.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../cubit/feedback_cubit.dart';
import '../cubit/feedback_state.dart';
import '../widgets/aspects_block.dart';
import '../widgets/detail_text_block.dart';
import '../widgets/feedback_meta_card.dart';
import '../widgets/feedback_summary_card.dart';
import '../widgets/status_selector.dart';
import '../widgets/ticket_section.dart';

class FeedbackDetailScreen extends StatefulWidget {
  const FeedbackDetailScreen({super.key, required this.item});

  final FeedbackItem item;

  @override
  State<FeedbackDetailScreen> createState() => _FeedbackDetailScreenState();
}

class _FeedbackDetailScreenState extends State<FeedbackDetailScreen> {
  static const _defaultStatuses = ['new', 'in_progress', 'resolved', 'closed'];

  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
    if (mounted) setState(() => _busy = false);
  }

  List<String> _statusesFor(FeedbackState state) => <String>{
    ..._defaultStatuses,
    ...state.items.map((e) => e.status).where((e) => e.isNotEmpty),
  }.toList();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(title: context.tr('details')),
    body: BlocBuilder<FeedbackCubit, FeedbackState>(
      builder: (context, state) {
        final item = state.items.firstWhere(
          (e) => e.id == widget.item.id,
          orElse: () => widget.item,
        );
        final cubit = context.read<FeedbackCubit>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            FeedbackSummaryCard(item: item),
            const SizedBox(height: 14),
            FeedbackMetaCard(item: item),
            DetailTextBlock(title: context.tr('summary'), text: item.summary),
            AspectsBlock(item: item),
            DetailTextBlock(
              title: context.tr('suggested_action'),
              text: item.action,
            ),
            DetailTextBlock(
              title: context.tr('suggested_reply'),
              text: item.reply,
              copyable: true,
            ),
            DetailTextBlock(
              title: context.tr('customer_reply'),
              text: item.customerReply,
            ),
            SectionTitle(context.tr('status')),
            StatusSelector(
              statuses: _statusesFor(state),
              selected: item.status,
              enabled: !_busy,
              onSelected: (status) =>
                  _run(() => cubit.setStatus(item.id, status)),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: context.tr('reanalyze'),
              loading: _busy,
              onTap: () => _run(() => cubit.reanalyze(item.id)),
            ),
            TicketSection(
              key: ValueKey('${item.id}-${item.status}'),
              id: item.id,
              trackCode: item.trackCode,
            ),
          ],
        );
      },
    ),
  );
}
