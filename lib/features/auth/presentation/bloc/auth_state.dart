part of 'auth_bloc.dart';

/// Authentication states
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state - not authenticated
class AuthInitial extends AuthState {}

/// Loading state during authentication
class AuthLoading extends AuthState {}

/// Authenticated successfully
class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);

  @override
  List<Object> get props => [user];
}

/// Tenant selection required (multiple tenants)
class TenantSelectionRequired extends AuthState {
  final User user;

  const TenantSelectionRequired(this.user);

  @override
  List<Object> get props => [user];
}

/// Authentication error
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class TenantSelected extends AuthState {
  final String tenantId;

  const TenantSelected(this.tenantId);

  @override
  List<Object?> get props => [tenantId];
}
