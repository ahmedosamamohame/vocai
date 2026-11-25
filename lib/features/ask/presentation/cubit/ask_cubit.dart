import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/ask_repository.dart';
import 'ask_state.dart';
import 'chat_message.dart';

class AskCubit extends Cubit<AskState> {
  AskCubit(this._repo) : super(const AskState());

  final AskRepository _repo;

  Future<void> init() async {
    try {
      final pending = await _repo.pending();
      if (pending != null) emit(state.copyWith(pending: pending));
    } catch (_) {}
  }

  Future<void> send(String question) async {
    final text = question.trim();
    if (text.isEmpty || state.busy) return;
    emit(
      state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(mine: true, text: text),
        ],
        busy: true,
      ),
    );
    try {
      final answer = await _repo.ask(text);
      emit(
        state.copyWith(
          messages: [
            ...state.messages,
            ChatMessage(
              mine: false,
              text: answer.answer,
              sources: answer.sources,
            ),
          ],
          busy: false,
          pending: answer.pending,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          messages: [
            ...state.messages,
            ChatMessage(mine: false, error: e),
          ],
          busy: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          messages: [
            ...state.messages,
            ChatMessage(mine: false, error: ApiException('error_generic')),
          ],
          busy: false,
        ),
      );
    }
  }

  Future<void> index() async {
    if (state.indexing) return;
    emit(state.copyWith(indexing: true));
    try {
      final pending = await _repo.index();
      emit(state.copyWith(indexing: false, pending: pending ?? state.pending));
    } catch (_) {
      emit(state.copyWith(indexing: false));
      rethrow;
    }
  }

  Future<void> loadFaq() async {
    if (state.faqBusy) return;
    emit(state.copyWith(faqBusy: true));
    try {
      final faqs = await _repo.faq();
      emit(state.copyWith(faqs: faqs, faqBusy: false, faqLoaded: true));
    } on ApiException catch (e) {
      emit(state.copyWith(faqBusy: false, faqError: e));
    } catch (_) {
      emit(
        state.copyWith(faqBusy: false, faqError: ApiException('error_generic')),
      );
    }
  }
}
