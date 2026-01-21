import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/dashboard_page.dart';
import '../../../features/auth/presentation/pages/tenant_selection_page.dart';
import '../../../features/auth/domain/entities/user.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/users/presentation/pages/user_groups_page.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  initialLocation: '/login',
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/select-tenant',
      builder: (context, state) {
        final user = state.extra as User;
        return TenantSelectionPage(user: user);
      },
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardPage(),
    ),
    GoRoute(
      path: '/user-groups',
      builder: (context, state) => const UserGroupsPage(),
    ),
  ],
  redirect: (context, state) async {
    final authRepository = context.read<AuthRepository>();
    final isAuthenticated = await authRepository.isAuthenticated();
    final isLoggingIn = state.matchedLocation == '/login';

    if (!isAuthenticated && !isLoggingIn) {
      return '/login';
    }

    if (isAuthenticated && isLoggingIn) {
      return '/dashboard';
    }

    return null;
  },
);
