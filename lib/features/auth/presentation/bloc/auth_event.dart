part of 'auth_bloc.dart';

/// Authentication events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

/// Check current authentication status
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Sign in with email and password
class SignInWithEmailPasswordEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInWithEmailPasswordEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [email, password];
}

/// Sign out current user
class SignOutEvent extends AuthEvent {
  const SignOutEvent();
}

/// Select tenant for multi-tenancy
class SelectTenantEvent extends AuthEvent {
  final String tenantId;

  const SelectTenantEvent(this.tenantId);

  @override
  List<Object> get props => [tenantId];
}
