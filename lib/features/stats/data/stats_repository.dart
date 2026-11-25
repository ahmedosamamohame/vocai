import '../../../core/models/stats.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class StatsRepository {
  StatsRepository(this._api);

  final ApiClient _api;

  Future<Stats> fetch() async {
    final response = await _api.get(ApiEndpoints.stats);
    return response is Map
        ? Stats.fromJson(Map<String, dynamic>.from(response))
        : Stats.empty();
  }
}
