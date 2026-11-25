import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../cubit/auth_status.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _business = TextEditingController();
  final _industry = TextEditingController();
  final _categories = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _business,
      _industry,
      _categories,
      _email,
      _password,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().register(
      businessName: _business.text.trim(),
      industry: _industry.text.trim(),
      categories: _categories.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      language: context.isAr ? 'ar' : 'en',
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listener: (context, auth) {
      if (auth.status == AuthStatus.authed) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    },
    builder: (context, auth) => AuthLayout(
      title: context.tr('register'),
      subtitle: context.tr('register_sub'),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _business,
                decoration: InputDecoration(
                  hintText: context.tr('business_name'),
                ),
                validator: (v) => validateRequired(context, v),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _industry,
                decoration: InputDecoration(hintText: context.tr('industry')),
                validator: (v) => validateRequired(context, v),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _categories,
                decoration: InputDecoration(
                  hintText: context.tr('categories_hint'),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(hintText: context.tr('email')),
                validator: (v) => validateEmail(context, v),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(hintText: context.tr('password')),
                validator: (v) => validatePassword(context, v),
              ),
            ],
          ),
        ),
        AuthErrorText(auth.error),
        const SizedBox(height: 22),
        PrimaryButton(
          label: context.tr('register'),
          loading: auth.loading,
          onTap: _submit,
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.tr('have_account')),
          ),
        ),
      ],
    ),
  );
}
