import 'json_parsers.dart';

class AspectStat {
  const AspectStat(
    this.name,
    this.positive,
    this.neutral,
    this.negative,
    this.total,
  );

  factory AspectStat.fromJson(Map<String, dynamic> json) => AspectStat(
    '${json['name']}',
    toInt(json['positive']),
    toInt(json['neutral']),
    toInt(json['negative']),
    toInt(json['total']),
  );

  final String name;
  final int positive, neutral, negative, total;
}
