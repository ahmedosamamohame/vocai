import 'package:flutter/foundation.dart';

class ApiConfig {
  static const envUrl = String.fromEnvironment('API_URL');

  static String get defaultBaseUrl {
    if (envUrl.isNotEmpty) return envUrl;
    final isAndroidDevice =
        defaultTargetPlatform == TargetPlatform.android && !kIsWeb;
    return isAndroidDevice ? 'http://10.0.2.2:8000' : 'http://localhost:8000';
  }
}
