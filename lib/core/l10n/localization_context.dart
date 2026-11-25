import 'package:flutter/widgets.dart';

import 'app_strings.dart';

extension LocalizationContext on BuildContext {
  String get languageCode => Localizations.localeOf(this).languageCode;

  String tr(String key) => AppStrings.t(languageCode, key);

  String en(String key) => AppStrings.t('en', key);

  bool get isAr => languageCode == 'ar';
}
