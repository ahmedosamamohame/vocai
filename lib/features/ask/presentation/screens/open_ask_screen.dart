import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/ask_repository.dart';
import '../cubit/ask_cubit.dart';
import 'ask_screen.dart';

void openAskScreen(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute(
    builder: (routeContext) => BlocProvider(
      create: (_) => AskCubit(routeContext.read<AskRepository>())..init(),
      child: const AskScreen(),
    ),
  ),
);
