import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/select_tenant.dart';

part 'auth_event.dart';
part 'auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailPassword signInWithEmailPassword;
  final SignInWithGoogle signInWithGoogle;
  final SignOut signOut;
  final SelectTenant selectTenant;

  AuthBloc({
    required this.signInWithEmailPassword,
    required this.signInWithGoogle,
    required this.signOut,
    required this.selectTenant,
  }) : super(AuthInitial()) {
    on<SignInWithEmailPasswordEvent>(_onSignInWithEmailPassword);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignOutEvent>(_onSignOut);
    on<SelectTenantEvent>(_onSelectTenant);
  }

  Future<void> _onSignInWithEmailPassword(
    SignInWithEmailPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await signInWithEmailPassword(
      email: event.email,
      password: event.password,
    );

    result.fold((failure) => emit(AuthError(failure.message)), (user) {
      if (user.tenants.length == 1) {
        // Auto-select if only one tenant
        _selectSingleTenant(user.tenants.first.id);
        emit(AuthAuthenticated(user));
      } else {
        // Show tenant selection if multiple
        emit(TenantSelectionRequired(user));
      }
    });
  }

  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await signInWithGoogle();

    result.fold((failure) => emit(AuthError(failure.message)), (user) {
      if (user.tenants.length == 1) {
        _selectSingleTenant(user.tenants.first.id);
        emit(AuthAuthenticated(user));
      } else {
        emit(TenantSelectionRequired(user));
      }
    });
  }

  Future<void> _onSignOut(SignOutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await signOut();
    emit(AuthInitial());
  }

  Future<void> _onSelectTenant(
    SelectTenantEvent event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TenantSelectionRequired) return;

    emit(AuthLoading());

    final result = await selectTenant(event.tenantId);

    result.fold(
      (failure) {
        // Restore previous state with error
        emit(TenantSelectionRequired(currentState.user));
        emit(AuthError(failure.message));
      },
      (_) {
        // Since we don't have the updated user from selectTenant (it returns void),
        // we emit Authenticated with the existing user.
        // The DioClient will handle the X-Tenant-ID header from now on.
        emit(AuthAuthenticated(currentState.user));
      },
    );
  }

  void _selectSingleTenant(String tenantId) {
    selectTenant(tenantId);
  }
}
