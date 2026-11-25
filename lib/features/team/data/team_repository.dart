import '../../../core/models/json_parsers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/team_member.dart';

class TeamRepository {
  TeamRepository(this._api);

  final ApiClient _api;

  Future<List<TeamMember>> list() async {
    final response = await _api.get(ApiEndpoints.team);
    return [
      for (final m in asList(response))
        if (m is Map) TeamMember.fromJson(m),
    ];
  }

  Future<void> add({
    required String email,
    required String password,
    required List<int> entityIds,
  }) => _api.post(ApiEndpoints.team, {
    'email': email,
    'password': password,
    'entity_ids': entityIds,
  });

  Future<void> setAccess(int id, List<int> entityIds) =>
      _api.patch(ApiEndpoints.teamById(id), {'entity_ids': entityIds});

  Future<void> remove(int id) => _api.delete(ApiEndpoints.teamById(id));
}
