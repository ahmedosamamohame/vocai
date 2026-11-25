import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/widgets/chips/choice_chip_row.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../cubit/ask_cubit.dart';
import '../cubit/ask_state.dart';
import '../widgets/chat_tab.dart';
import '../widgets/faq_tab.dart';

class AskScreen extends StatefulWidget {
  const AskScreen({super.key});

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  static const _chatTab = 'tab_chat';
  static const _faqTab = 'tab_faq';

  String _tab = _chatTab;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(title: context.tr('ask_title')),
    body: BlocBuilder<AskCubit, AskState>(
      builder: (context, state) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: ChoiceChipRow(
              values: const [_chatTab, _faqTab],
              selected: _tab,
              onSelected: (value) => setState(() => _tab = value),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tab == _chatTab ? 0 : 1,
              children: [
                ChatTab(state: state),
                FaqTab(state: state),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
