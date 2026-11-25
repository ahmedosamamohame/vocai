import 'json_parsers.dart';

class AskSource {
  const AskSource({
    required this.id,
    required this.text,
    required this.sentiment,
  });

  factory AskSource.fromJson(Map<String, dynamic> json) => AskSource(
    id: '${json['id']}',
    text: '${json['text'] ?? ''}',
    sentiment: normalizeSentiment('${json['sentiment'] ?? ''}'),
  );

  final String id, text, sentiment;
}
