import 'json_parsers.dart';

class Aspect {
  const Aspect(this.name, this.sentiment);

  final String name, sentiment;

  static List<Aspect> listFromJson(dynamic value) {
    if (value is! List) return [];
    return [
      for (final e in value)
        if (e is Map && '${e['name'] ?? ''}'.isNotEmpty)
          Aspect(
            '${e['name']}',
            normalizeSentiment('${e['sentiment'] ?? 'neutral'}'),
          ),
    ];
  }
}
