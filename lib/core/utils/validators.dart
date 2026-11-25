import 'package:flutter/widgets.dart';

import '../l10n/localization_context.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateRequired(BuildContext context, String? value) =>
    (value == null || value.trim().isEmpty) ? context.tr('required') : null;

String? validateEmail(BuildContext context, String? value) =>
    validateRequired(context, value) ??
    (_emailPattern.hasMatch(value!.trim())
        ? null
        : context.tr('invalid_email'));

String? validatePassword(BuildContext context, String? value) =>
    validateRequired(context, value) ??
    (value!.length < 8 ? context.tr('short_password') : null);
