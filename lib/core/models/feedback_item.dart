import 'aspect.dart';
import 'json_parsers.dart';

class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.text,
    required this.type,
    required this.channel,
    required this.status,
    required this.sentiment,
    required this.category,
    required this.priority,
    required this.summary,
    required this.action,
    required this.reply,
    required this.date,
    required this.score,
    required this.error,
    required this.customerName,
    required this.customerPhone,
    required this.customerReply,
    required this.product,
    required this.aspects,
    required this.brands,
    required this.entityName,
    required this.trackCode,
    required this.rating,
  });

  factory FeedbackItem.fromJson(Map<String, dynamic> json) {
    final analysis = json['analysis'] is Map
        ? Map<String, dynamic>.from(json['analysis'] as Map)
        : <String, dynamic>{};

    String pick(List<String> keys) {
      for (final source in [json, analysis]) {
        for (final key in keys) {
          final value = source[key];
          if (value != null && '$value'.isNotEmpty && '$value' != 'null') {
            return '$value';
          }
        }
      }
      return '';
    }

    final score = json['sentiment_score'] ?? analysis['sentiment_score'];
    return FeedbackItem(
      id: pick(['id']),
      text: pick(['text']),
      type: pick(['type']),
      channel: pick(['channel']),
      status: json['status']?.toString() ?? '',
      sentiment: normalizeSentiment(pick(['sentiment'])),
      category: pick(['category']),
      priority: pick(['priority']),
      summary: pick(['summary']),
      action: pick(['suggested_action']),
      reply: pick(['suggested_reply']),
      date: formatDate(pick(['created_at'])),
      score: score is num ? score.toInt() : null,
      error: pick(['error']),
      customerName: pick(['customer_name']),
      customerPhone: pick(['customer_phone']),
      customerReply: pick(['customer_reply']),
      product: pick(['product_ref']),
      entityName: pick(['entity_name']),
      trackCode: pick(['track_code']),
      rating: json['rating'] is num ? (json['rating'] as num).toInt() : null,
      aspects: Aspect.listFromJson(analysis['aspects'] ?? json['aspects']),
      brands: toStringList(
        analysis['mentioned_brands'] ?? json['mentioned_brands'],
      ),
    );
  }

  final String id;
  final String text;
  final String type;
  final String channel;
  final String status;
  final String sentiment;
  final String category;
  final String priority;
  final String summary;
  final String action;
  final String reply;
  final String date;
  final String error;
  final String customerName;
  final String customerPhone;
  final String customerReply;
  final String product;
  final String entityName;
  final String trackCode;
  final int? score;
  final int? rating;
  final List<Aspect> aspects;
  final List<String> brands;
}
