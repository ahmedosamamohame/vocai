import 'json_parsers.dart';

class Problem {
  const Problem({
    required this.id,
    required this.title,
    required this.summary,
    required this.priority,
    required this.lastAt,
    required this.count,
    required this.openCount,
    required this.score,
    required this.feedbackIds,
  });

  factory Problem.fromJson(Map<String, dynamic> json) {
    final rawIds = json['feedback_ids'] is List
        ? json['feedback_ids'] as List
        : const [];
    return Problem(
      id: '${json['id']}',
      title: '${json['title'] ?? ''}',
      summary: '${json['summary'] ?? ''}',
      priority: '${json['priority'] ?? ''}',
      lastAt: '${json['last_at'] ?? ''}'
          .replaceAll('null', '')
          .split('T')
          .first,
      count: toInt(json['count']),
      openCount: toInt(json['open_count']),
      score: toInt(json['score']),
      feedbackIds: [for (final e in rawIds) '$e'],
    );
  }

  final String id, title, summary, priority, lastAt;
  final int count, openCount, score;
  final List<String> feedbackIds;
}
