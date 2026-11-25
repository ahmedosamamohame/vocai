import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/cubit/auth_state.dart';
import '../features/auth/presentation/cubit/auth_status.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/shell/presentation/screens/manager_shell_screen.dart';
import '../features/shell/presentation/screens/shell_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Widget _screenFor(AuthState auth) => switch (auth.status) {
    AuthStatus.unknown => const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    ),
    AuthStatus.authed =>
      auth.isManager ? const ManagerShellScreen() : const ShellScreen(),
    AuthStatus.guest => const LoginScreen(),
  };

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, auth) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: KeyedSubtree(
        key: ValueKey('${auth.status}-${auth.isManager}'),
        child: _screenFor(auth),
      ),
    ),
  );
}
