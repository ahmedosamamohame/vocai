import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/layout/titled_app_bar.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../feedback/presentation/cubit/feedback_cubit.dart';
import '../../../feedback/presentation/screens/feedback_list_screen.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class ManagerShellScreen extends StatefulWidget {
  const ManagerShellScreen({super.key});

  @override
  State<ManagerShellScreen> createState() => _ManagerShellScreenState();
}

class _ManagerShellScreenState extends State<ManagerShellScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FeedbackCubit>().load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: TitledAppBar(
      title: context.read<AuthCubit>().state.name,
      actions: [
        IconButton(
          icon: const Icon(Icons.translate_rounded),
          onPressed: () => context.read<SettingsCubit>().toggleLang(),
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => context.read<AuthCubit>().logout(),
        ),
      ],
    ),
    body: const FeedbackListScreen(),
  );
}
