import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// بيخزّن التوكن في التخزين الآمن (Keychain / Keystore) بدل SharedPreferences.
/// وبينقل التوكن القديم تلقائيًا من SharedPreferences أول ما يتقرا.
class TokenStorage {
  TokenStorage(this._prefs, [FlutterSecureStorage? secure])
    : _secure = secure ?? const FlutterSecureStorage();

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  Future<String?> read() async {
    try {
      final token = await _secure.read(key: StorageKeys.token);
      if (token != null && token.isNotEmpty) return token;
    } catch (_) {}
    final legacy = _prefs.getString(StorageKeys.token);
    if (legacy != null && legacy.isNotEmpty) {
      await write(legacy);
      return legacy;
    }
    return null;
  }

  Future<void> write(String token) async {
    try {
      await _secure.write(key: StorageKeys.token, value: token);
      await _prefs.remove(StorageKeys.token);
    } catch (_) {
      await _prefs.setString(StorageKeys.token, token);
    }
  }

  Future<void> clear() async {
    try {
      await _secure.delete(key: StorageKeys.token);
    } catch (_) {}
    await _prefs.remove(StorageKeys.token);
  }
}
