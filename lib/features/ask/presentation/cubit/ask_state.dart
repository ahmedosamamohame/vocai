import '../../../../core/models/faq_item.dart';
import '../../../../core/network/api_exception.dart';
import 'chat_message.dart';

class AskState {
  const AskState({
    this.messages = const [],
    this.busy = false,
    this.pending = 0,
    this.indexing = false,
    this.faqs = const [],
    this.faqBusy = false,
    this.faqLoaded = false,
    this.faqError,
  });

  final List<ChatMessage> messages;
  final bool busy, indexing, faqBusy, faqLoaded;
  final int pending;
  final List<FaqItem> faqs;
  final ApiException? faqError;

  AskState copyWith({
    List<ChatMessage>? messages,
    bool? busy,
    int? pending,
    bool? indexing,
    List<FaqItem>? faqs,
    bool? faqBusy,
    bool? faqLoaded,
    ApiException? faqError,
  }) => AskState(
    messages: messages ?? this.messages,
    busy: busy ?? this.busy,
    pending: pending ?? this.pending,
    indexing: indexing ?? this.indexing,
    faqs: faqs ?? this.faqs,
    faqBusy: faqBusy ?? this.faqBusy,
    faqLoaded: faqLoaded ?? this.faqLoaded,
    faqError: faqError,
  );
}
