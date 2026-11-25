import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../features/ask/data/ask_repository.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/connect/data/tenant_repository.dart';
import '../features/entities/data/entities_repository.dart';
import '../features/feedback/data/ticket_repository.dart';
import '../features/team/data/team_repository.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/feedback/data/feedback_repository.dart';
import '../features/feedback/presentation/cubit/feedback_cubit.dart';
import '../features/problems/data/problems_repository.dart';
import '../features/problems/presentation/cubit/problems_cubit.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import '../features/stats/data/stats_repository.dart';
import '../features/stats/presentation/cubit/stats_cubit.dart';

class AppDependencies {
  AppDependencies._({
    required this.settings,
    required this.api,
    required this.ask,
    required this.entities,
    required this.feedbackRepo,
    required this.problemsRepo,
    required this.team,
    required this.tenant,
    required this.tickets,
    required this.auth,
    required this.feedback,
    required this.problems,
    required this.stats,
  });

  factory AppDependencies.create(SharedPreferences prefs) {
    final settings = SettingsCubit(prefs);
    final api = ApiClient(settings.state.baseUrl);
    final auth = AuthCubit(AuthRepository(api), prefs, TokenStorage(prefs))
      ..init();
    api.onUnauthorized = () => auth.logout();
    final feedbackRepo = FeedbackRepository(api);
    final problemsRepo = ProblemsRepository(api);
    return AppDependencies._(
      settings: settings,
      api: api,
      ask: AskRepository(api),
      entities: EntitiesRepository(api),
      feedbackRepo: feedbackRepo,
      problemsRepo: problemsRepo,
      team: TeamRepository(api),
      tenant: TenantRepository(api),
      tickets: TicketRepository(api),
      auth: auth,
      feedback: FeedbackCubit(feedbackRepo),
      problems: ProblemsCubit(problemsRepo),
      stats: StatsCubit(StatsRepository(api)),
    );
  }

  final SettingsCubit settings;
  final ApiClient api;
  final AskRepository ask;
  final EntitiesRepository entities;
  final FeedbackRepository feedbackRepo;
  final ProblemsRepository problemsRepo;
  final TeamRepository team;
  final TenantRepository tenant;
  final TicketRepository tickets;
  final AuthCubit auth;
  final FeedbackCubit feedback;
  final ProblemsCubit problems;
  final StatsCubit stats;
}
