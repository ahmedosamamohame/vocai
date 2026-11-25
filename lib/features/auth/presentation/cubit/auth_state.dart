import 'package:equatable/equatable.dart';

import '../../../../core/constants/user_roles.dart';
import '../../../../core/network/api_exception.dart';
import 'auth_status.dart';

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.loading = false,
    this.error,
    this.name = '',
    this.role = UserRoles.owner,
  });

  final AuthStatus status;
  final bool loading;
  final ApiException? error;
  final String name, role;

  bool get isManager => role == UserRoles.manager;

  @override
  List<Object?> get props => [status, loading, error, name, role];
}
