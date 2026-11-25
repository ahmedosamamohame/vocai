import 'ask_source.dart';
import 'json_parsers.dart';

class AskAnswer {
  const AskAnswer({
    required this.answer,
    required this.sources,
    required this.pending,
  });

  factory AskAnswer.fromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'] is List
        ? json['sources'] as List
        : const [];
    return AskAnswer(
      answer: '${json['answer'] ?? ''}',
      sources: [
        for (final e in rawSources)
          if (e is Map) AskSource.fromJson(Map<String, dynamic>.from(e)),
      ],
      pending: toInt(json['pending']),
    );
  }

  final String answer;
  final List<AskSource> sources;
  final int pending;
}
