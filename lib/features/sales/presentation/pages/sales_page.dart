import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../../../core/widgets/shell_links.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../inventory/domain/usecases/item_usecases.dart';
import '../../../inventory/domain/usecases/uom_usecases.dart';
import '../../../inventory/domain/usecases/brand_usecases.dart';
import '../../../inventory/domain/usecases/category_usecases.dart';
import '../../../inventory/domain/usecases/group_usecases.dart';
import '../../../inventory/domain/usecases/tax_usecases.dart';
import '../../../inventory/domain/usecases/godown_usecases.dart';
import '../../../contacts/presentation/bloc/contact_bloc.dart';
import '../../../contacts/domain/repositories/contact_repository.dart';
import '../../../contacts/domain/usecases/contact_usecases.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/sales_repository.dart';
import '../../domain/usecases/sales_usecases.dart';
import '../bloc/sales_bloc.dart';
import 'create_sales_order_page.dart';
import 'sales_invoices_page.dart'; // Import the new page

/// Sales tab content for the home shell
class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  SalesBloc? _salesBloc;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging ||
        _tabController.index == _tabController.animation?.value) {
      if (_salesBloc != null) {
        if (_tabController.index == 0) {
          _salesBloc!.add(const LoadSalesOrdersEvent());
        } else {
          _salesBloc!.add(const LoadSalesInvoicesEvent());
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = context.read<SalesRepository>();
        _salesBloc = SalesBloc(
          getSalesOrders: GetSalesOrders(repository),
          createSalesOrderUseCase: CreateSalesOrder(repository),
          updateSalesOrderUseCase: UpdateSalesOrder(repository),
          deleteSalesOrderUseCase: DeleteSalesOrder(repository),
          // Sales Invoice use cases
          getSalesInvoices: GetSalesInvoices(repository),
          getSalesInvoice: GetSalesInvoice(repository),
          createSalesInvoice: CreateSalesInvoice(repository),
          updateSalesInvoice: UpdateSalesInvoice(repository),
          deleteSalesInvoice: DeleteSalesInvoice(repository),
          postSalesInvoice: PostSalesInvoice(repository),
        )..add(const LoadSalesOrdersEvent()); // Initial load order
        return _salesBloc!;
      },
      child: Builder(
        builder: (context) {
          return ShellActionRegistration(
            attach: (links, action) => links.newSale = action,
            action: () {
              _tabController.animateTo(0);
              _showCreateOrderDialog(context);
            },
            child: Column(
              children: [
                Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Sales',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'Orders'),
                          Tab(text: 'Invoices'),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: const [_SalesOrdersView(), SalesInvoicesPage()],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SalesOrdersView extends StatelessWidget {
  const _SalesOrdersView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Refresh button inside the view?
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<SalesBloc>().add(const LoadSalesOrdersEvent());
              },
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<SalesBloc, SalesState>(
            builder: (context, state) {
              if (state is SalesLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is SalesError) {
                return Center(child: Text(state.message));
              } else if (state is SalesLoaded) {
                if (state.orders.isEmpty) {
                  return const Center(child: Text('No Sales Orders found'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.orders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return SalesOrderListItem(order: state.orders[index]);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.bottomRight,
            child: FloatingActionButton.extended(
              onPressed: () => _showCreateOrderDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Order'),
            ),
          ),
        ),
      ],
    );
  }
}

void _showCreateOrderDialog(BuildContext context) {
  final orderKey = GlobalKey<CreateSalesOrderPageState>();
  PopupEditor.show(
    context: context,
    title: 'Create Sales Order',
    onSave: () => orderKey.currentState?.save(),
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<SalesBloc>()),
        BlocProvider(
          create: (context) {
            final contactRepo = context.read<ContactRepository>();
            return ContactBloc(
              getContacts: GetContacts(contactRepo),
              createContact: CreateContact(contactRepo),
              updateContact: UpdateContact(contactRepo),
              deleteContact: DeleteContact(contactRepo),
            )..add(const LoadContactsEvent());
          },
        ),
        BlocProvider(
          create: (context) {
            final inventoryRepo = context.read<InventoryRepository>();
            return InventoryBloc(
              getItems: GetItems(inventoryRepo),
              getUoms: GetUoms(inventoryRepo),
              getBrands: GetBrands(inventoryRepo),
              getItemCategories: GetItemCategories(inventoryRepo),
              getInventoryGroups: GetInventoryGroups(inventoryRepo),
              getTaxMasters: GetTaxMasters(inventoryRepo),
              getGodowns: GetGodowns(inventoryRepo),
              createItem: CreateItem(inventoryRepo),
              updateItem: UpdateItem(inventoryRepo),
              deleteItem: DeleteItem(inventoryRepo),
              createUom: CreateUom(inventoryRepo),
              updateUom: UpdateUom(inventoryRepo),
              deleteUom: DeleteUom(inventoryRepo),
              createInventoryGroup: CreateInventoryGroup(inventoryRepo),
              updateInventoryGroup: UpdateInventoryGroup(inventoryRepo),
              deleteInventoryGroup: DeleteInventoryGroup(inventoryRepo),
              createGodown: CreateGodown(inventoryRepo),
              updateGodown: UpdateGodown(inventoryRepo),
              deleteGodown: DeleteGodown(inventoryRepo),
              createTaxMaster: CreateTaxMaster(inventoryRepo),
              updateTaxMaster: UpdateTaxMaster(inventoryRepo),
              deleteTaxMaster: DeleteTaxMaster(inventoryRepo),
            )..add(const LoadInventoryEvent());
          },
        ),
      ],
      child: CreateSalesOrderPage(key: orderKey),
    ),
  );
}

class SalesOrderListItem extends StatelessWidget {
  final SalesOrder order;
  const SalesOrderListItem({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to Order Details
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  _buildStatusBadge(context, order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.customer.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateFormat.format(order.orderDate),
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    Helpers.formatCurrency(order.totalAmount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, SalesOrderStatus status) {
    Color color;
    switch (status) {
      case SalesOrderStatus.draft:
        color = Colors.grey;
        break;
      case SalesOrderStatus.pending:
        color = Colors.orange;
        break;
      case SalesOrderStatus.completed:
        color = Colors.green;
        break;
      case SalesOrderStatus.cancelled:
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
