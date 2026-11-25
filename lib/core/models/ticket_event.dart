import 'json_parsers.dart';

class TicketEvent {
  const TicketEvent({
    required this.kind,
    required this.oldValue,
    required this.newValue,
    required this.text,
    required this.date,
    required this.isPublic,
  });

  factory TicketEvent.fromJson(Map<String, dynamic> json) => TicketEvent(
    kind: '${json['kind'] ?? ''}',
    oldValue: json['old_value'] == null ? '' : '${json['old_value']}',
    newValue: json['new_value'] == null ? '' : '${json['new_value']}',
    text: json['text'] == null ? '' : '${json['text']}',
    date: formatDate('${json['created_at'] ?? ''}'),
    isPublic: json['is_public'] == true,
  );

  final String kind, oldValue, newValue, text, date;
  final bool isPublic;
}
