import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';
import '../../../../core/utils/toast.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/chips/choice_chip_row.dart';
import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../cubit/feedback_cubit.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key});

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  static const _types = ['complaint', 'praise', 'suggestion', 'question'];
  static const _channels = ['app', 'web', 'whatsapp'];

  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  String _type = 'complaint';
  String _channel = 'app';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<FeedbackCubit>().submit(
        text: _text.text.trim(),
        type: _type,
        channel: _channel,
      );
      if (!mounted) return;
      showToast(context, context.tr('sent'));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() {
        _busy = false;
        _error = errorMessage(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(title: context.tr('add_customer')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          context.tr('type'),
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        ChoiceChipRow(
          values: _types,
          selected: _type,
          onSelected: (v) => setState(() => _type = v),
        ),
        const SizedBox(height: 14),
        Text(
          context.tr('channel'),
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        ChoiceChipRow(
          values: _channels,
          selected: _channel,
          onSelected: (v) => setState(() => _channel = v),
        ),
        const SizedBox(height: 14),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _text,
            minLines: 5,
            maxLines: 8,
            decoration: InputDecoration(hintText: context.tr('feedback_text')),
            validator: (v) => validateRequired(context, v),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: const TextStyle(color: AppColors.bad)),
          ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: context.tr('submit'),
          onTap: _send,
          loading: _busy,
        ),
      ],
    ),
  );
}
