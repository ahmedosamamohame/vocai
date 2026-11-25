import 'package:flutter_bloc/flutter_bloc.dart';

import '../network/api_exception.dart';
import 'load_state.dart';
import 'load_status.dart';

class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this.loader) : super(const LoadState());

  final Future<T> Function() loader;

  Future<void> load() async {
    emit(LoadState<T>(status: LoadStatus.loading, data: state.data));
    try {
      emit(LoadState<T>(status: LoadStatus.ok, data: await loader()));
    } on ApiException catch (e) {
      emit(LoadState<T>(status: LoadStatus.error, error: e));
    } catch (_) {
      emit(
        LoadState<T>(
          status: LoadStatus.error,
          error: ApiException('error_generic'),
        ),
      );
    }
  }
}
