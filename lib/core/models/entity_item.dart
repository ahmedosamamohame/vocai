import 'json_parsers.dart';

class EntityItem {
  const EntityItem({
    required this.id,
    required this.type,
    required this.name,
    required this.code,
    required this.formPath,
    required this.isActive,
    required this.feedbackCount,
    required this.negativeCount,
    required this.avgRating,
  });

  factory EntityItem.fromJson(Map<String, dynamic> json) => EntityItem(
    id: toInt(json['id']),
    type: '${json['type'] ?? 'other'}',
    name: '${json['name'] ?? ''}',
    code: '${json['code'] ?? ''}',
    formPath: '${json['form_path'] ?? ''}',
    isActive: json['is_active'] != false,
    feedbackCount: toInt(json['feedback_count']),
    negativeCount: toInt(json['negative_count']),
    avgRating: json['avg_rating'] is num
        ? (json['avg_rating'] as num).toDouble()
        : null,
  );

  final int id, feedbackCount, negativeCount;
  final String type, name, code, formPath;
  final bool isActive;
  final double? avgRating;
}
