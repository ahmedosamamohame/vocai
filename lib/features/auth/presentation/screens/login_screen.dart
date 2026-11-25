import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/localization_context.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_layout.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(_email.text.trim(), _password.text);
    }
  }

  void _openRegister() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const RegisterScreen()));

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, auth) => AuthLayout(
      title: context.tr('login'),
      subtitle: context.tr('login_sub'),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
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
                validator: (v) => validateRequired(context, v),
              ),
            ],
          ),
        ),
        AuthErrorText(auth.error),
        const SizedBox(height: 22),
        PrimaryButton(
          label: context.tr('login'),
          loading: auth.loading,
          onTap: _submit,
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: _openRegister,
            child: Text(context.tr('no_account')),
          ),
        ),
      ],
    ),
  );
}
