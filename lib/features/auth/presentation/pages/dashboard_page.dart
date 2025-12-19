import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('algoTailor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () {}),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Row(
        children: [
          // Navigation Rail for quick access on larger screens
          if (MediaQuery.of(context).size.width > 900)
            _buildNavigationRail(context),

          // Main content area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back, Admin',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary Cards
                  _buildSummaryCards(context),
                  const SizedBox(height: 32),

                  // Module Shortcuts
                  Text('Quick Links', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildQuickLinks(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
                SizedBox(height: 12),
                Text(
                  'algoTailor Store',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  'admin@algotailor.com',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          _buildDrawerItem(context, 'Dashboard', Icons.dashboard, '/dashboard'),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Masters',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          _buildDrawerItem(context, 'Inventory', Icons.inventory, '/inventory'),
          _buildDrawerItem(context, 'Contacts', Icons.contacts, '/contacts'),
          _buildDrawerItem(
            context,
            'Accounts',
            Icons.account_balance,
            '/accounts',
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Transactions',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          _buildDrawerItem(context, 'Sales', Icons.shopping_cart, '/sales'),
          _buildDrawerItem(context, 'Purchases', Icons.receipt, '/purchases'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Close drawer
        context.go(route);
      },
    );
  }

  Widget _buildNavigationRail(BuildContext context) {
    return NavigationRail(
      selectedIndex: 0,
      onDestinationSelected: (int index) {
        if (index == 1) context.go('/inventory');
      },
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: Text('Inventory'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.shopping_bag_outlined),
          selectedIcon: Icon(Icons.shopping_bag),
          label: Text('Sales'),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildStatCard(
          context,
          'Total Sales',
          '\$12,450',
          Icons.attach_money,
          Colors.green,
        ),
        _buildStatCard(
          context,
          'Pending Invoices',
          '24',
          Icons.pending_actions,
          Colors.orange,
        ),
        _buildStatCard(
          context,
          'Low Stock Items',
          '8',
          Icons.warning_amber,
          Colors.red,
        ),
        _buildStatCard(
          context,
          'New Customers',
          '12',
          Icons.people_outline,
          Colors.blue,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Container(
      width: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              Icon(icon, color: color),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 : 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2.5,
      children: [
        _buildLinkItem(
          context,
          'Add New Product',
          Icons.add_box_outlined,
          '/inventory',
        ),
        _buildLinkItem(
          context,
          'New Sale',
          Icons.point_of_sale_outlined,
          '/sales/create',
        ),
        _buildLinkItem(
          context,
          'New Purchase',
          Icons.shopping_cart_checkout_outlined,
          '/purchases/create',
        ),
        _buildLinkItem(
          context,
          'New Contact',
          Icons.person_add_outlined,
          '/contacts',
        ),
        _buildLinkItem(
          context,
          'Generate Report',
          Icons.bar_chart_outlined,
          '/dashboard',
        ),
        _buildLinkItem(
          context,
          'Store Settings',
          Icons.settings_outlined,
          '/dashboard',
        ),
      ],
    );
  }

  Widget _buildLinkItem(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.secondary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.secondary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
