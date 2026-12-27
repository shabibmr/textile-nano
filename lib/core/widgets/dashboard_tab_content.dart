import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../features/reports/presentation/bloc/dashboard_bloc.dart';
import '../../features/reports/presentation/bloc/dashboard_state.dart';
import '../../features/settings/presentation/pages/email_settings_page.dart';
import 'shell_links.dart';

/// Dashboard tab content showing statistics and quick links
/// This replaces the body content of the old DashboardPage
class DashboardTabContent extends StatelessWidget {
  const DashboardTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.welcomeAdmin,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          // Summary Cards
          BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoadInProgress) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DashboardLoadSuccess) {
                return _buildSummaryCards(context, state.stats);
              } else if (state is DashboardLoadFailure) {
                return Center(child: Text(state.message));
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 32),

          // Module Shortcuts
          Text(
            AppLocalizations.of(context)!.quickLinks,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildQuickLinks(context),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, DashboardStats stats) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildStatCard(
          context,
          AppLocalizations.of(context)!.totalSales,
          '\$${stats.totalSales.toStringAsFixed(2)}',
          Icons.attach_money,
          Colors.green,
        ),
        _buildStatCard(
          context,
          AppLocalizations.of(context)!.pendingInvoices,
          stats.pendingOrders.toString(),
          Icons.pending_actions,
          Colors.orange,
        ),
        _buildStatCard(
          context,
          AppLocalizations.of(context)!.lowStockItems,
          stats.lowStockItems.toString(),
          Icons.warning_amber,
          Colors.red,
        ),
        _buildStatCard(
          context,
          AppLocalizations.of(context)!.newCustomers,
          stats.totalCustomers.toString(),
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
          AppLocalizations.of(context)!.addNewProduct,
          Icons.add_box_outlined,
          () => _open(
            context,
            HomeTab.inventory,
            ShellLinksScope.of(context).addProduct,
          ),
        ),
        _buildLinkItem(
          context,
          AppLocalizations.of(context)!.newSale,
          Icons.point_of_sale_outlined,
          () => _open(
            context,
            HomeTab.sales,
            ShellLinksScope.of(context).newSale,
          ),
        ),
        _buildLinkItem(
          context,
          AppLocalizations.of(context)!.newPurchase,
          Icons.shopping_cart_checkout_outlined,
          () => _open(
            context,
            HomeTab.purchases,
            ShellLinksScope.of(context).newPurchase,
          ),
        ),
        _buildLinkItem(
          context,
          AppLocalizations.of(context)!.newContact,
          Icons.person_add_outlined,
          () => _open(
            context,
            HomeTab.contacts,
            ShellLinksScope.of(context).addContact,
          ),
        ),
        _buildLinkItem(
          context,
          AppLocalizations.of(context)!.generateReport,
          Icons.bar_chart_outlined,
          () => ShellLinksScope.of(context).selectTab?.call(HomeTab.reports),
        ),
        _buildLinkItem(
          context,
          AppLocalizations.of(context)!.storeSettings,
          Icons.settings_outlined,
          () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const EmailSettingsPage(),
              ),
            );
          },
        ),
      ],
    );
  }

  void _open(BuildContext context, int tab, VoidCallback? action) {
    ShellLinksScope.of(context).selectTab?.call(tab);
    action?.call();
  }

  Widget _buildLinkItem(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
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
