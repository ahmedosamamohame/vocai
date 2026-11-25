import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/feedback_item.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/state/load_status.dart';
import '../../data/feedback_repository.dart';
import 'feedback_state.dart';

class FeedbackCubit extends Cubit<FeedbackState> {
  FeedbackCubit(this._repo) : super(const FeedbackState());

  final FeedbackRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      emit(state.copyWith(status: LoadStatus.ok, items: await _repo.list()));
    } on ApiException catch (e) {
      emit(state.copyWith(status: LoadStatus.error, error: e));
    } catch (_) {
      emit(
        state.copyWith(
          status: LoadStatus.error,
          error: ApiException('error_generic'),
        ),
      );
    }
  }

  void setSentiment(String value) => emit(state.copyWith(sentiment: value));

  void setPriority(String value) => emit(state.copyWith(priority: value));

  void setQuery(String value) => emit(state.copyWith(query: value));

  Future<void> setStatus(String id, String status) async =>
      _replace(await _repo.setStatus(id, status));

  Future<void> reanalyze(String id) async =>
      _replace(await _repo.reanalyze(id));

  Future<void> submit({
    required String text,
    required String type,
    required String channel,
  }) async {
    await _repo.submit(text: text, type: type, channel: channel);
    await load();
  }

  void _replace(FeedbackItem updated) => emit(
    state.copyWith(
      status: LoadStatus.ok,
      items: [for (final e in state.items) e.id == updated.id ? updated : e],
    ),
  );
}
