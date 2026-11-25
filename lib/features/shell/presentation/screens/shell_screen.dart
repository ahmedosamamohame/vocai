import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../connect/presentation/screens/connect_screen.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../feedback/presentation/screens/feedback_list_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../problems/presentation/cubit/problems_cubit.dart';
import '../../../problems/presentation/screens/problems_screen.dart';
import '../../../stats/presentation/cubit/stats_cubit.dart';
import '../../../stats/presentation/screens/stats_screen.dart';
import '../widgets/floating_nav.dart';
import '../widgets/tab_fade.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<FeedbackCubit>().load();
    context.read<StatsCubit>().load();
    context.read<ProblemsCubit>().load();
  }

  void _select(int value) => setState(() => _index = value);

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: Stack(
      children: [
        IndexedStack(
          index: _index,
          children: [
            TabFade(
              active: _index == 0,
              child: HomeScreen(onNavigate: _select),
            ),
            TabFade(active: _index == 1, child: const FeedbackListScreen()),
            TabFade(active: _index == 2, child: const ProblemsScreen()),
            TabFade(active: _index == 3, child: const StatsScreen()),
            TabFade(active: _index == 4, child: const ConnectScreen()),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 20,
          child: Center(
            child: FloatingNav(index: _index, onChanged: _select),
          ),
        ),
      ],
    ),
  );
}
