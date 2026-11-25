import '../../../core/models/entity_item.dart';
import '../../../core/models/json_parsers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class EntitiesRepository {
  EntitiesRepository(this._api);

  final ApiClient _api;

  Future<List<EntityItem>> list() async {
    final response = await _api.get(ApiEndpoints.entities);
    return [
      for (final e in asList(response))
        if (e is Map) EntityItem.fromJson(Map<String, dynamic>.from(e)),
    ];
  }

  Future<void> setActive(int id, bool active) =>
      _api.patch(ApiEndpoints.entityById(id), {'is_active': active});

  Future<void> add({required String type, required String name}) =>
      _api.post(ApiEndpoints.entities, {'type': type, 'name': name});
}
