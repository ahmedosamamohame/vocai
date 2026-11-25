import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// بيانات النشاط + مفاتيح الربط + أدوات الإدارة (digest / استيراد).
class TenantRepository {
  TenantRepository(this._api);

  final ApiClient _api;

  void setBaseUrl(String url) => _api.setBase(url);

  Future<void> checkHealth() => _api.get(ApiEndpoints.health);

  Future<dynamic> fetch() => _api.get(ApiEndpoints.tenant);

  Future<dynamic> update({
    required String name,
    required String industry,
    required String categories,
    required String telegramChatId,
  }) => _api.patch(ApiEndpoints.tenant, {
    'name': name,
    'industry': industry,
    'categories': categories,
    'telegram_chat_id': telegramChatId,
  });

  Future<dynamic> suggestCategories({
    required String industry,
    required String language,
  }) => _api.post(ApiEndpoints.suggestCategories, {
    'industry': industry,
    'language': language,
  });

  Future<dynamic> rotatePublicKey() => _api.post(ApiEndpoints.rotatePublicKey);

  Future<dynamic> rotateApiKey() => _api.post(ApiEndpoints.rotateApiKey);

  Future<dynamic> sendDigest() => _api.post(ApiEndpoints.digestSend);
}
