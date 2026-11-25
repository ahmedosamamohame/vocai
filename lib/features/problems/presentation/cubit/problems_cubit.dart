import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/problem.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/state/load_status.dart';
import '../../data/problems_repository.dart';

class ProblemsCubit extends Cubit<LoadState<List<Problem>>> {
  ProblemsCubit(this._repo) : super(const LoadState<List<Problem>>());

  final ProblemsRepository _repo;

  Future<void> load() async {
    emit(
      LoadState<List<Problem>>(status: LoadStatus.loading, data: state.data),
    );
    try {
      emit(
        LoadState<List<Problem>>(
          status: LoadStatus.ok,
          data: await _repo.list(),
        ),
      );
    } on ApiException catch (e) {
      emit(LoadState<List<Problem>>(status: LoadStatus.error, error: e));
    } catch (_) {
      emit(
        LoadState<List<Problem>>(
          status: LoadStatus.error,
          error: ApiException('error_generic'),
        ),
      );
    }
  }

  Future<void> rebuild() async {
    emit(
      LoadState<List<Problem>>(
        status: LoadStatus.ok,
        data: await _repo.rebuild(),
      ),
    );
  }
}
