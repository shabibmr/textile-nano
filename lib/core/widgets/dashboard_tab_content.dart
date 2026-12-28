import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../features/reports/presentation/bloc/dashboard_bloc.dart';
import '../../features/reports/presentation/bloc/dashboard_event.dart';
import '../../features/reports/presentation/bloc/dashboard_state.dart';
import '../../features/settings/presentation/pages/email_settings_page.dart';
import '../utils/helpers.dart';
import 'shell_links.dart';

/// Dashboard tab content showing statistics and quick links
/// This replaces the body content of the old DashboardPage
class DashboardTabContent extends StatelessWidget {
  const DashboardTabContent({super.key});

  static const _maxContentWidth = 1200.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        final padding = compact ? 16.0 : 24.0;
        final gap = compact ? 12.0 : 16.0;
        final width = math.min(
          constraints.maxWidth - 2 * padding,
          _maxContentWidth,
        );
        // Enlarged text needs wider cards, so fewer of them fit in a row.
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        int fit(double minWidth) =>
            ((width + gap) / (minWidth * textScale + gap)).floor();
        // Cards and links. A short last row stays the same card width.
        final cardsFit = fit(150);
        final cardColumns = cardsFit >= 4 ? 4 : (cardsFit >= 2 ? 2 : 1);
        final linkColumns = fit(136).clamp(1, 3);

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.welcomeAdmin,
                    style:
                        (compact
                                ? theme.textTheme.headlineSmall
                                : theme.textTheme.headlineMedium)
                            ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: padding),

                  // Summary Cards
                  BlocBuilder<DashboardBloc, DashboardState>(
                    builder: (context, state) {
                      if (state is DashboardLoadInProgress) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is DashboardLoadSuccess) {
                        return _buildRows(
                          _buildSummaryCards(context, state.stats),
                          cardColumns,
                          gap,
                        );
                      } else if (state is DashboardLoadFailure) {
                        return _buildLoadError(context);
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  SizedBox(height: padding + 8),

                  // Module Shortcuts
                  Text(
                    AppLocalizations.of(context)!.quickLinks,
                    style: theme.textTheme.titleLarge,
                  ),
                  SizedBox(height: gap),
                  _buildRows(_buildQuickLinks(context), linkColumns, gap),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Equal-width columns whose rows are as tall as their tallest child.
  Widget _buildRows(List<Widget> children, int columns, double gap) {
    return Column(
      children: [
        for (var start = 0; start < children.length; start += columns) ...[
          if (start > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = start; i < start + columns; i++) ...[
                  if (i > start) SizedBox(width: gap),
                  Expanded(
                    child: i < children.length
                        ? children[i]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLoadError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dashboardLoadError,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () =>
              context.read<DashboardBloc>().add(DashboardRefreshRequested()),
          child: Text(l10n.retry),
        ),
      ],
    );
  }

  List<Widget> _buildSummaryCards(BuildContext context, DashboardStats stats) {
    return [
      _buildStatCard(
        context,
        AppLocalizations.of(context)!.totalSales,
        Helpers.formatCurrency(stats.totalSales),
        Icons.payments_outlined,
        Colors.green,
      ),
      _buildStatCard(
        context,
        AppLocalizations.of(context)!.pendingOrders,
        stats.pendingOrders.toString(),
        Icons.pending_actions,
        Colors.orange,
      ),
      _buildStatCard(
        context,
        AppLocalizations.of(context)!.overdueWorkOrders,
        stats.overdueWorkOrders.toString(),
        Icons.event_busy_outlined,
        Colors.red,
      ),
      _buildStatCard(
        context,
        AppLocalizations.of(context)!.lowStock,
        stats.lowStockItems.toString(),
        Icons.inventory_2_outlined,
        Colors.brown,
      ),
      _buildStatCard(
        context,
        AppLocalizations.of(context)!.customers,
        stats.totalCustomers.toString(),
        Icons.people_outline,
        Colors.blue,
      ),
    ];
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              const SizedBox(width: 8),
              Icon(icon, color: color),
            ],
          ),
          const SizedBox(height: 12),
          // A long amount shrinks to stay on one line.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildQuickLinks(BuildContext context) {
    return [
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
        () =>
            _open(context, HomeTab.sales, ShellLinksScope.of(context).newSale),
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
    ];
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
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            const SizedBox(width: 12),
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
