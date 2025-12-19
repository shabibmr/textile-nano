import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/dashboard_page.dart';
import '../../../features/auth/presentation/pages/tenant_selection_page.dart';
import '../../../features/auth/domain/entities/user.dart';
import '../../../features/inventory/presentation/pages/inventory_page.dart';
import '../../../features/contacts/presentation/pages/contacts_page.dart';
import '../../../features/accounts/presentation/pages/accounts_page.dart';
import '../../../features/sales/presentation/pages/sales_page.dart';
import '../../../features/sales/presentation/pages/create_sales_order_page.dart';
import '../../../features/contacts/presentation/bloc/contact_bloc.dart';
import '../../../features/inventory/presentation/bloc/inventory_bloc.dart';
import '../../../features/sales/presentation/bloc/sales_bloc.dart';
import '../../../features/purchases/presentation/pages/purchases_page.dart';
import '../../../features/purchases/presentation/pages/create_purchase_order_page.dart';
import '../../../features/purchases/presentation/bloc/purchase_bloc.dart';
import '../di/injection.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';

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
      path: '/inventory',
      builder: (context, state) => const InventoryPage(),
    ),
    GoRoute(
      path: '/contacts',
      builder: (context, state) => const ContactsPage(),
    ),
    GoRoute(
      path: '/accounts',
      builder: (context, state) => const AccountsPage(),
    ),
    GoRoute(path: '/sales', builder: (context, state) => const SalesPage()),
    GoRoute(
      path: '/sales/create',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<SalesBloc>()),
          BlocProvider.value(value: getIt<ContactBloc>()),
          BlocProvider.value(value: getIt<InventoryBloc>()),
        ],
        child: const CreateSalesOrderPage(),
      ),
    ),
    GoRoute(
      path: '/purchases',
      builder: (context, state) => const PurchasesPage(),
    ),
    GoRoute(
      path: '/purchases/create',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<PurchaseBloc>()),
          BlocProvider.value(value: getIt<ContactBloc>()),
          BlocProvider.value(value: getIt<InventoryBloc>()),
        ],
        child: const CreatePurchaseOrderPage(),
      ),
    ),
    // TODO: Add routes for Transactions and Reports
  ],
  redirect: (context, state) async {
    final authRepository = getIt<AuthRepository>();
    final isAuthenticated = await authRepository.isAuthenticated();
    final isLoggingIn = state.matchedLocation == '/login';

    if (!isAuthenticated) {
      return isLoggingIn ? null : '/login';
    }

    if (isLoggingIn) {
      return '/dashboard';
    }

    return null;
  },
);
