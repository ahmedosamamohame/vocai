import 'package:flutter/material.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_message.dart';

class AuthErrorText extends StatelessWidget {
  const AuthErrorText(this.error, {super.key});

  final ApiException? error;

  @override
  Widget build(BuildContext context) => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            errorMessage(context, error),
            style: const TextStyle(color: AppColors.bad),
          ),
        );
}
