import 'package:flutter_test/flutter_test.dart';
import 'package:vocai/core/models/problem.dart';
import 'package:vocai/core/network/api_client.dart';
import 'package:vocai/core/network/api_exception.dart';
import 'package:vocai/core/state/load_status.dart';
import 'package:vocai/features/problems/data/problems_repository.dart';
import 'package:vocai/features/problems/presentation/cubit/problems_cubit.dart';

class _FakeProblemsRepo extends ProblemsRepository {
  _FakeProblemsRepo({this.fail = false}) : super(ApiClient('http://localhost'));

  final bool fail;

  @override
  Future<List<Problem>> list() async {
    if (fail) throw ApiException('error_network');
    return [
      Problem.fromJson({'id': 1, 'title': 'Slow service', 'count': 3}),
    ];
  }

  @override
  Future<List<Problem>> rebuild() async => [];
}

void main() {
  test('ProblemsCubit emits ok with data on success', () async {
    final cubit = ProblemsCubit(_FakeProblemsRepo());
    await cubit.load();
    expect(cubit.state.status, LoadStatus.ok);
    expect(cubit.state.data?.single.title, 'Slow service');
    expect(cubit.state.data?.single.count, 3);
  });

  test('ProblemsCubit emits error on ApiException', () async {
    final cubit = ProblemsCubit(_FakeProblemsRepo(fail: true));
    await cubit.load();
    expect(cubit.state.status, LoadStatus.error);
    expect(cubit.state.error?.key, 'error_network');
  });

  test('ProblemsCubit.rebuild replaces data', () async {
    final cubit = ProblemsCubit(_FakeProblemsRepo());
    await cubit.load();
    await cubit.rebuild();
    expect(cubit.state.data, isEmpty);
  });
}
