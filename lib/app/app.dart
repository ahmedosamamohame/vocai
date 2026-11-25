import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/ask/data/ask_repository.dart';
import '../features/connect/data/tenant_repository.dart';
import '../features/entities/data/entities_repository.dart';
import '../features/feedback/data/feedback_repository.dart';
import '../features/feedback/data/ticket_repository.dart';
import '../features/problems/data/problems_repository.dart';
import '../features/team/data/team_repository.dart';
import 'app_dependencies.dart';
import 'vocai_material_app.dart';

class VocaiApp extends StatefulWidget {
  const VocaiApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<VocaiApp> createState() => _VocaiAppState();
}

class _VocaiAppState extends State<VocaiApp> {
  late final AppDependencies _deps = AppDependencies.create(widget.prefs);

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AskRepository>.value(value: _deps.ask),
      RepositoryProvider<EntitiesRepository>.value(value: _deps.entities),
      RepositoryProvider<FeedbackRepository>.value(value: _deps.feedbackRepo),
      RepositoryProvider<ProblemsRepository>.value(value: _deps.problemsRepo),
      RepositoryProvider<TeamRepository>.value(value: _deps.team),
      RepositoryProvider<TenantRepository>.value(value: _deps.tenant),
      RepositoryProvider<TicketRepository>.value(value: _deps.tickets),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _deps.settings),
        BlocProvider.value(value: _deps.auth),
        BlocProvider.value(value: _deps.feedback),
        BlocProvider.value(value: _deps.problems),
        BlocProvider.value(value: _deps.stats),
      ],
      child: const VocaiMaterialApp(),
    ),
  );
}
