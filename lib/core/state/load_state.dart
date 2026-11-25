import '../network/api_exception.dart';
import 'load_status.dart';

class LoadState<T> {
  const LoadState({this.status = LoadStatus.loading, this.data, this.error});

  final LoadStatus status;
  final T? data;
  final ApiException? error;
}
