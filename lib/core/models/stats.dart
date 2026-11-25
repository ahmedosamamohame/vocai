import 'aspect_stat.dart';
import 'json_parsers.dart';

class Stats {
  const Stats({
    this.total = 0,
    this.positive = 0,
    this.negative = 0,
    this.neutral = 0,
    this.unanalyzed = 0,
    this.avg,
    this.byCategory = const {},
    this.byPriority = const {},
    this.byStatus = const {},
    this.topBrands = const {},
    this.topAspects = const [],
  });

  factory Stats.empty() => const Stats();

  factory Stats.fromJson(Map<String, dynamic> json) {
    final sentiments = toCountMap(json['by_sentiment']);
    final avg = json['avg_sentiment_score'];
    final rawAspects = json['top_aspects'] is List
        ? json['top_aspects'] as List
        : const [];
    return Stats(
      total: toInt(json['total']),
      positive: sentiments['positive'] ?? 0,
      negative: sentiments['negative'] ?? 0,
      neutral: sentiments['neutral'] ?? 0,
      unanalyzed: sentiments['unanalyzed'] ?? 0,
      avg: avg is num ? avg.toDouble() : null,
      byCategory: toCountMap(json['by_category']),
      byPriority: toCountMap(json['by_priority']),
      byStatus: toCountMap(json['by_status']),
      topBrands: toCountMap(json['top_brands']),
      topAspects: [
        for (final e in rawAspects)
          if (e is Map) AspectStat.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }

  final int total, positive, negative, neutral, unanalyzed;
  final double? avg;
  final Map<String, int> byCategory, byPriority, byStatus, topBrands;
  final List<AspectStat> topAspects;

  double share(int value) => total == 0 ? 0 : (value / total).clamp(0.0, 1.0);
}
