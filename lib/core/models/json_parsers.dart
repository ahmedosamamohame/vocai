int toInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

Map<String, int> toCountMap(dynamic value) {
  final result = <String, int>{};
  if (value is Map) value.forEach((k, v) => result['$k'] = toInt(v));
  return result;
}

List<String> toStringList(dynamic value) => value is List
    ? [
        for (final e in value)
          if ('$e'.isNotEmpty) '$e',
      ]
    : [];

List<dynamic> asList(dynamic data) {
  if (data is List) return data;
  if (data is Map) {
    for (final key in ['items', 'data', 'results', 'feedback']) {
      if (data[key] is List) return data[key] as List;
    }
  }
  return [];
}

String normalizeSentiment(String raw) {
  final value = raw.toLowerCase();
  if (value.isEmpty || value == 'null') return 'unanalyzed';
  if (value.contains('pos')) return 'positive';
  if (value.contains('neg')) return 'negative';
  return 'neutral';
}

String formatDate(String raw) {
  final date = DateTime.tryParse(raw)?.toLocal();
  if (date == null) return raw.split('T').first;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} ${two(date.hour)}:${two(date.minute)}';
}
