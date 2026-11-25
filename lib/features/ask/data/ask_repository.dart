import '../../../core/models/ask_answer.dart';
import '../../../core/models/faq_item.dart';
import '../../../core/models/json_parsers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class AskRepository {
  AskRepository(this._api);

  final ApiClient _api;

  /// عدد الآراء اللي لسه ما اتعملهاش index (null لو الرد مش معروف).
  Future<int?> pending() async {
    final response = await _api.get(ApiEndpoints.askStatus);
    return response is Map ? toInt(response['pending']) : null;
  }

  Future<AskAnswer> ask(String question) async {
    final response = await _api.post(ApiEndpoints.ask, {'question': question});
    return AskAnswer.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<int?> index() async {
    final response = await _api.post(ApiEndpoints.askIndex);
    return response is Map ? toInt(response['pending']) : null;
  }

  Future<List<FaqItem>> faq() async {
    final response = await _api.post(ApiEndpoints.faq);
    return asList(response)
        .whereType<Map>()
        .map((e) => FaqItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
