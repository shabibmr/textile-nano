import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_in_with_apple.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/select_tenant.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailPassword signInWithEmailPassword;
  final SignInWithGoogle signInWithGoogle;
  final SignInWithApple signInWithApple;
  final SignOut signOut;
  final SelectTenant selectTenant;
  final GetCurrentUser getCurrentUser;

  AuthBloc({
    required this.signInWithEmailPassword,
    required this.signInWithGoogle,
    required this.signInWithApple,
    required this.signOut,
    required this.selectTenant,
    required this.getCurrentUser,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<SignInWithEmailPasswordEvent>(_onSignInWithEmailPassword);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignInWithAppleEvent>(_onSignInWithApple);
    on<SignOutEvent>(_onSignOut);
    on<SelectTenantEvent>(_onSelectTenant);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUser();
    result.fold(
      (_) => emit(AuthInitial()),
      (user) {
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthInitial());
        }
      },
    );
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

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) {
        if (user.tenants.length == 1) {
          _selectSingleTenant(user.tenants.first.id);
          emit(AuthAuthenticated(user));
        } else if (user.tenants.length > 1) {
          emit(TenantSelectionRequired(user));
        } else {
          emit(AuthAuthenticated(user));
        }
      },
    );
  }

  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await signInWithGoogle();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) {
        if (user.tenants.length == 1) {
          _selectSingleTenant(user.tenants.first.id);
          emit(AuthAuthenticated(user));
        } else if (user.tenants.length > 1) {
          emit(TenantSelectionRequired(user));
        } else {
          emit(AuthAuthenticated(user));
        }
      },
    );
  }

  Future<void> _onSignInWithApple(
    SignInWithAppleEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await signInWithApple();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) {
        if (user.tenants.length == 1) {
          _selectSingleTenant(user.tenants.first.id);
          emit(AuthAuthenticated(user));
        } else if (user.tenants.length > 1) {
          emit(TenantSelectionRequired(user));
        } else {
          emit(AuthAuthenticated(user));
        }
      },
    );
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
        // we emit TenantSelected and then Authenticated to ensure all listeners are satisfied.
        emit(TenantSelected(event.tenantId));
        emit(AuthAuthenticated(currentState.user));
      },
    );
  }

  void _selectSingleTenant(String tenantId) {
    selectTenant(tenantId);
  }
}
