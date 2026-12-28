import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../features/settings/presentation/bloc/language_cubit.dart';
import '../../features/settings/presentation/bloc/theme_cubit.dart';
import '../../features/settings/presentation/bloc/theme_state.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/contacts/presentation/pages/contacts_page.dart';
import '../../features/tailoring/presentation/work_orders_page.dart';
import '../../features/accounts/presentation/pages/accounts_page.dart';
import '../../features/sales/presentation/pages/sales_page.dart';
import '../../features/purchases/presentation/pages/purchases_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/reports/presentation/bloc/dashboard_bloc.dart';
import '../../features/reports/presentation/bloc/dashboard_event.dart';

import '../../features/users/presentation/pages/user_groups_page.dart';
import '../../features/hr/presentation/pages/departments_page.dart';
import '../../features/hr/presentation/pages/designations_page.dart';
import 'dashboard_tab_content.dart';
import 'shell_links.dart';
import '../../features/reports/presentation/pages/reports_page.dart';

/// Main shell widget for the single-page app architecture.
/// Provides tab-based navigation with persistent state using IndexedStack.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final ShellLinks _links = ShellLinks();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Tabs in the phone's bottom bar. "More" lists all of them.
  static const _phoneTabs = [
    HomeTab.dashboard,
    HomeTab.workOrders,
    HomeTab.sales,
    HomeTab.contacts,
  ];

  // List of all feature tabs
  final List<_TabConfig> _tabs = const [
    _TabConfig(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
    ),
    _TabConfig(
      label: 'Reports',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
    ),
    _TabConfig(
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
    ),
    _TabConfig(
      label: 'Contacts',
      icon: Icons.contacts_outlined,
      selectedIcon: Icons.contacts,
    ),
    _TabConfig(
      label: 'Work orders',
      icon: Icons.content_cut_outlined,
      selectedIcon: Icons.content_cut,
    ),
    _TabConfig(
      label: 'Accounts',
      icon: Icons.account_balance_outlined,
      selectedIcon: Icons.account_balance,
    ),
    _TabConfig(
      label: 'Sales',
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
    ),
    _TabConfig(
      label: 'Purchases',
      icon: Icons.receipt_outlined,
      selectedIcon: Icons.receipt,
    ),
    _TabConfig(
      label: 'Groups',
      icon: Icons.group_outlined,
      selectedIcon: Icons.group,
    ),
    _TabConfig(
      label: 'Departments',
      icon: Icons.business_outlined,
      selectedIcon: Icons.business,
    ),
    _TabConfig(
      label: 'Designations',
      icon: Icons.badge_outlined,
      selectedIcon: Icons.badge,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.sizeOf(context).width < 600;

    _links.selectTab = _select;

    return ShellLinksScope(
      links: _links,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: isPhone ? _buildDrawer() : null,
        appBar: AppBar(
          // The drawer opens from "More" in the bottom bar.
          automaticallyImplyLeading: false,
          title: Text(AppLocalizations.of(context)!.appTitle),
          actions: [
            // Language Selector
            BlocBuilder<LanguageCubit, LanguageState>(
              builder: (context, state) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.language),
                  tooltip: 'Language',
                  onSelected: (String languageCode) {
                    context.read<LanguageCubit>().changeLanguage(languageCode);
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'en',
                          child: Text('English'),
                        ),
                        const PopupMenuItem<String>(
                          value: 'ar',
                          child: Text('العربية'),
                        ),
                      ],
                );
              },
            ),
            // Theme Switcher
            BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return IconButton(
                  icon: Icon(
                    state.themeMode == ThemeMode.light
                        ? Icons.light_mode
                        : state.themeMode == ThemeMode.dark
                        ? Icons.dark_mode
                        : Icons.brightness_auto,
                  ),
                  tooltip: 'Toggle Theme',
                  onPressed: () {
                    final newMode = state.themeMode == ThemeMode.light
                        ? ThemeMode.dark
                        : state.themeMode == ThemeMode.dark
                        ? ThemeMode.system
                        : ThemeMode.light;
                    context.read<ThemeCubit>().updateTheme(newMode);
                  },
                );
              },
            ),
            // Notifications
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () {
                // TODO: Implement notifications
              },
            ),
            // User Profile
            PopupMenuButton<String>(
              icon: const Icon(Icons.person_outline),
              tooltip: 'Profile',
              onSelected: (value) {
                if (value == 'logout') {
                  context.read<AuthBloc>().add(const SignOutEvent());
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'profile', child: Text('Profile')),
                const PopupMenuItem(value: 'logout', child: Text('Logout')),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            // Side menu; scrolls when the window is too short for every tab
            if (!isPhone) ...[
              NavigationRail(
                scrollable: true,
                selectedIndex: _selectedIndex,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                destinations: _tabs.map((tab) {
                  return NavigationRailDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: Text(tab.label),
                  );
                }).toList(),
              ),
              const VerticalDivider(thickness: 1, width: 1),
            ],

            // Main content area with IndexedStack for persistent state
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  const DashboardTabContent(),
                  const ReportsPage(),
                  const InventoryPage(),
                  ContactsPage(),
                  const WorkOrdersPage(),
                  AccountsPage(),
                  SalesPage(),
                  PurchasesPage(),
                  UserGroupsPage(),
                  DepartmentsPage(),
                  DesignationsPage(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: isPhone ? _buildBottomBar() : null,
      ),
    );
  }

  void _select(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    if (index == HomeTab.dashboard) {
      context.read<DashboardBloc>().add(DashboardRefreshRequested());
    }
  }

  Widget _buildBottomBar() {
    final position = _phoneTabs.indexOf(_selectedIndex);
    return NavigationBar(
      // Any tab that is not in the bar shows as "More".
      selectedIndex: position < 0 ? _phoneTabs.length : position,
      onDestinationSelected: (index) => index < _phoneTabs.length
          ? _select(_phoneTabs[index])
          : _scaffoldKey.currentState!.openDrawer(),
      destinations: [
        for (final index in _phoneTabs)
          NavigationDestination(
            icon: Icon(_tabs[index].icon),
            selectedIcon: Icon(_tabs[index].selectedIcon),
            label: _tabs[index].label,
          ),
        const NavigationDestination(icon: Icon(Icons.menu), label: 'More'),
      ],
    );
  }

  Widget _buildDrawer() {
    return NavigationDrawer(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        _scaffoldKey.currentState!.closeDrawer();
        _select(index);
      },
      children: [
        const SizedBox(height: 12),
        for (final tab in _tabs)
          NavigationDrawerDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: Text(tab.label),
          ),
      ],
    );
  }
}

/// Configuration for each tab in the navigation
class _TabConfig {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _TabConfig({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
