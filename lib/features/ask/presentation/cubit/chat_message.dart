import '../../../../core/models/ask_source.dart';
import '../../../../core/network/api_exception.dart';

class ChatMessage {
  const ChatMessage({
    required this.mine,
    this.text = '',
    this.sources = const [],
    this.error,
  });

  final bool mine;
  final String text;
  final List<AskSource> sources;
  final ApiException? error;
}
