import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/models/ask_source.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../feedback/presentation/screens/open_feedback_detail.dart';
import '../cubit/ask_cubit.dart';
import '../cubit/ask_state.dart';
import 'chat_bubble.dart';
import 'chat_input_bar.dart';
import 'pending_banner.dart';
import 'suggestion_tile.dart';

class ChatTab extends StatefulWidget {
  const ChatTab({super.key, required this.state});

  final AskState state;

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  static const _suggestionKeys = ['ask_q1', 'ask_q2', 'ask_q3'];

  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  });

  Future<void> _ask(String question) async {
    _text.clear();
    final sending = context.read<AskCubit>().send(question);
    _scrollToBottom();
    await sending;
    _scrollToBottom();
  }

  Future<void> _index() async {
    try {
      await context.read<AskCubit>().index();
      if (mounted) showToast(context, context.tr('index_done'));
    } on ApiException catch (e) {
      if (mounted) showToast(context, errorMessage(context, e));
    }
  }

  void _openSource(AskSource source) {
    final matches = context.read<FeedbackCubit>().state.items.where(
      (e) => e.id == source.id,
    );
    if (matches.isNotEmpty) openFeedbackDetail(context, matches.first);
  }

  Widget _intro() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          context.tr('ask_intro'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.6),
        ),
      ),
      for (final key in _suggestionKeys)
        SuggestionTile(
          label: context.tr(key),
          onTap: () => _ask(context.tr(key)),
        ),
    ],
  );

  Widget _busyIndicator() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.all(8),
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            children: [
              PendingBanner(
                pending: state.pending,
                indexing: state.indexing,
                onIndex: _index,
              ),
              if (state.messages.isEmpty) _intro(),
              for (final message in state.messages)
                ChatBubble(message: message, onSourceTap: _openSource),
              if (state.busy) _busyIndicator(),
            ],
          ),
        ),
        ChatInputBar(
          controller: _text,
          busy: state.busy,
          onSend: () => _ask(_text.text),
          onSubmitted: _ask,
        ),
      ],
    );
  }
}
