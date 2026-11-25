import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/constants/storage_keys.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs)
    : super(
        SettingsState(
          _prefs.getString(StorageKeys.language) ?? 'ar',
          ApiConfig.defaultBaseUrl,
        ),
      );

  final SharedPreferences _prefs;

  void toggleLang() {
    final lang = state.lang == 'ar' ? 'en' : 'ar';
    _prefs.setString(StorageKeys.language, lang);
    emit(SettingsState(lang, state.baseUrl));
  }

  void setBaseUrl(String url) {
    _prefs.setString(StorageKeys.baseUrl, url);
    emit(SettingsState(state.lang, url));
  }
}
