import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  void setToken(String? token) => _api.setToken(token);

  Future<dynamic> login(String email, String password) =>
      _api.post(ApiEndpoints.login, {'email': email, 'password': password});

  Future<dynamic> register({
    required String businessName,
    required String industry,
    required String categories,
    required String email,
    required String password,
    required String language,
  }) => _api.post(ApiEndpoints.signup, {
    'business_name': businessName,
    'industry': industry,
    'categories': categories,
    'email': email,
    'password': password,
    'language': language,
  });
}
