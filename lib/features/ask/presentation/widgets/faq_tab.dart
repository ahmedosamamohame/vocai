import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../cubit/ask_cubit.dart';
import '../cubit/ask_state.dart';
import 'faq_card.dart';

class FaqTab extends StatelessWidget {
  const FaqTab({super.key, required this.state});

  final AskState state;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(
          context.tr('faq_hint'),
          style: const TextStyle(color: AppColors.muted, height: 1.6),
        ),
      ),
      PrimaryButton(
        label: context.tr('faq_build'),
        loading: state.faqBusy,
        onTap: context.read<AskCubit>().loadFaq,
      ),
      const SizedBox(height: 14),
      if (state.faqError != null)
        Text(
          errorMessage(context, state.faqError),
          style: const TextStyle(color: AppColors.bad),
        )
      else if (state.faqLoaded && state.faqs.isEmpty)
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            context.tr('faq_empty'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, height: 1.6),
          ),
        ),
      for (final faq in state.faqs) FaqCard(faq: faq),
    ],
  );
}
