import '../../../core/models/ticket_event.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class TicketRepository {
  TicketRepository(this._api);

  final ApiClient _api;

  Future<List<TicketEvent>> events(String feedbackId) async {
    final response = await _api.get(ApiEndpoints.feedbackById(feedbackId));
    final raw = response is Map && response['events'] is List
        ? response['events'] as List
        : const [];
    return [
      for (final e in raw)
        if (e is Map) TicketEvent.fromJson(Map<String, dynamic>.from(e)),
    ];
  }

  Future<void> addNote(
    String feedbackId,
    String text, {
    required bool isPublic,
  }) => _api.post(ApiEndpoints.feedbackEvents(feedbackId), {
    'text': text,
    'is_public': isPublic,
  });
}
