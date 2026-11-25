import 'package:flutter/widgets.dart';

import '../l10n/localization_context.dart';
import '../network/api_exception.dart';

String errorMessage(BuildContext context, ApiException? error) => error == null
    ? context.tr('error_generic')
    : (error.detail ?? context.tr(error.key));
