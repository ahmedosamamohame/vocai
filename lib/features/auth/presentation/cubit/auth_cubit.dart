import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/constants/user_roles.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/auth_repository.dart';
import 'auth_state.dart';
import 'auth_status.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo, this._prefs, this._tokens) : super(const AuthState());

  final AuthRepository _repo;
  final SharedPreferences _prefs;
  final TokenStorage _tokens;

  Future<void> init() async {
    final token = await _tokens.read();
    if (token == null) {
      emit(const AuthState(status: AuthStatus.guest));
      return;
    }
    _repo.setToken(token);
    emit(
      AuthState(
        status: AuthStatus.authed,
        name: _prefs.getString(StorageKeys.userName) ?? '',
        role: _prefs.getString(StorageKeys.role) ?? UserRoles.owner,
      ),
    );
  }

  Future<void> login(String email, String password) =>
      _startSession(() => _repo.login(email, password));

  Future<void> register({
    required String businessName,
    required String industry,
    required String categories,
    required String email,
    required String password,
    required String language,
  }) => _startSession(
    () => _repo.register(
      businessName: businessName,
      industry: industry,
      categories: categories,
      email: email,
      password: password,
      language: language,
    ),
  );

  Future<void> logout() async {
    await _tokens.clear();
    await _prefs.remove(StorageKeys.role);
    _repo.setToken(null);
    emit(const AuthState(status: AuthStatus.guest));
  }

  Future<void> _startSession(Future<dynamic> Function() request) async {
    emit(const AuthState(status: AuthStatus.guest, loading: true));
    try {
      final response = await request();
      final token = response is Map ? response['token']?.toString() : null;
      if (token == null) throw ApiException('error_generic');
      final tenant = response['tenant'];
      final name = tenant is Map ? (tenant['name']?.toString() ?? '') : '';
      final role = response['role']?.toString() == UserRoles.manager
          ? UserRoles.manager
          : UserRoles.owner;
      await _tokens.write(token);
      await _prefs.setString(StorageKeys.userName, name);
      await _prefs.setString(StorageKeys.role, role);
      _repo.setToken(token);
      emit(AuthState(status: AuthStatus.authed, name: name, role: role));
    } on ApiException catch (e) {
      emit(AuthState(status: AuthStatus.guest, error: e));
    }
  }
}
