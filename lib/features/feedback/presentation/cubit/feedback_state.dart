import '../../../../core/models/feedback_item.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/state/load_status.dart';

class FeedbackState {
  const FeedbackState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.error,
    this.sentiment = 'all',
    this.priority = 'all',
    this.query = '',
  });

  final LoadStatus status;
  final List<FeedbackItem> items;
  final ApiException? error;
  final String sentiment, priority, query;

  List<FeedbackItem> get visible => items.where(_matches).toList();

  bool _matches(FeedbackItem item) {
    if (sentiment != 'all' && item.sentiment != sentiment) return false;
    if (priority != 'all' && item.priority != priority) return false;
    if (query.isEmpty) return true;
    final needle = query.toLowerCase();
    return item.text.toLowerCase().contains(needle) ||
        item.entityName.toLowerCase().contains(needle);
  }

  FeedbackState copyWith({
    LoadStatus? status,
    List<FeedbackItem>? items,
    ApiException? error,
    String? sentiment,
    String? priority,
    String? query,
  }) => FeedbackState(
    status: status ?? this.status,
    items: items ?? this.items,
    error: error,
    sentiment: sentiment ?? this.sentiment,
    priority: priority ?? this.priority,
    query: query ?? this.query,
  );
}
