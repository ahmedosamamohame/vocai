import '../../../../core/models/stats.dart';
import '../../../../core/state/load_cubit.dart';
import '../../data/stats_repository.dart';

class StatsCubit extends LoadCubit<Stats> {
  StatsCubit(StatsRepository repo) : super(repo.fetch);
}
