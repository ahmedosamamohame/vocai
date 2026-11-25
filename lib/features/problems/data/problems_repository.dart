import '../../../core/models/feedback_item.dart';
import '../../../core/models/json_parsers.dart';
import '../../../core/models/problem.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class ProblemsRepository {
  ProblemsRepository(this._api);

  final ApiClient _api;

  Future<List<Problem>> list() async =>
      _parse(await _api.get(ApiEndpoints.problems));

  Future<List<Problem>> rebuild() async =>
      _parse(await _api.post(ApiEndpoints.rebuildProblems));

  Future<List<FeedbackItem>> feedbackFor(int problemId) async {
    final response = await _api.get(ApiEndpoints.problemFeedback(problemId));
    return asList(response)
        .whereType<Map>()
        .map((e) => FeedbackItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<Problem> _parse(dynamic response) =>
      asList(response)
          .whereType<Map>()
          .map((e) => Problem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
}
