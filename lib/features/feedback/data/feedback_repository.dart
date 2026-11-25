import '../../../core/models/feedback_item.dart';
import '../../../core/models/json_parsers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class FeedbackRepository {
  FeedbackRepository(this._api);

  final ApiClient _api;

  Future<List<FeedbackItem>> list({int limit = 200}) async {
    final response = await _api.get(
      ApiEndpoints.feedback,
      query: {'limit': limit},
    );
    return asList(response).whereType<Map>().map(_parse).toList();
  }

  Future<FeedbackItem> setStatus(String id, String status) async => _parse(
    await _api.patch(ApiEndpoints.feedbackById(id), {'status': status}),
  );

  Future<FeedbackItem> reanalyze(String id) async =>
      _parse(await _api.post(ApiEndpoints.reanalyze(id)));

  Future<void> submit({
    required String text,
    required String type,
    required String channel,
  }) => _api.post(ApiEndpoints.feedback, {
    'text': text,
    'type': type,
    'channel': channel,
  });

  /// استيراد CSV. بيرجّع الرد الخام (imported / skipped_duplicates / unknown_entities).
  Future<dynamic> importCsv(String csv) =>
      _api.post(ApiEndpoints.importFeedback, {'csv_text': csv});

  FeedbackItem _parse(dynamic raw) =>
      FeedbackItem.fromJson(Map<String, dynamic>.from(raw as Map));
}
