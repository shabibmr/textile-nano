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
import '../../domain/entities/purchase_order.dart';
import '../../domain/repositories/purchase_repository.dart';
import '../../domain/usecases/purchase_usecases.dart';
import '../bloc/purchase_bloc.dart';
import '../bloc/purchase_event.dart';
import '../bloc/purchase_state.dart';
import 'create_purchase_order_page.dart';

/// Purchases tab content for the home shell
class PurchasesPage extends StatelessWidget {
  const PurchasesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repo = context.read<PurchaseRepository>();
        return PurchaseBloc(
          getPurchaseOrders: GetPurchaseOrders(repo),
          createPurchaseOrder: CreatePurchaseOrder(repo),
          updatePurchaseOrder: UpdatePurchaseOrder(repo),
          deletePurchaseOrder: DeletePurchaseOrder(repo),
        )..add(const LoadPurchaseOrdersEvent());
      },
      child: Builder(
        builder: (context) {
          return ShellActionRegistration(
            attach: (links, action) => links.newPurchase = action,
            action: () => _showCreateOrderDialog(context),
            child: Column(
              children: [
                Container(
                  color: Theme.of(context).colorScheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Purchase Orders',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          context.read<PurchaseBloc>().add(
                            const LoadPurchaseOrdersEvent(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: BlocBuilder<PurchaseBloc, PurchaseState>(
                    builder: (context, state) {
                      if (state is PurchaseLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is PurchaseError) {
                        return Center(child: Text(state.message));
                      } else if (state is PurchaseLoaded) {
                        if (state.orders.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No Purchase Orders found',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.orders.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            return PurchaseOrderListItem(
                              order: state.orders[index],
                            );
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
                      label: const Text('New Purchase'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCreateOrderDialog(BuildContext context) {
    final purchaseKey = GlobalKey<CreatePurchaseOrderPageState>();
    PopupEditor.show(
      context: context,
      title: 'Create Purchase Order',
      onSave: () => purchaseKey.currentState?.save(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<PurchaseBloc>()),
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
        child: CreatePurchaseOrderPage(key: purchaseKey),
      ),
    );
  }
}

class PurchaseOrderListItem extends StatelessWidget {
  final PurchaseOrder order;
  const PurchaseOrderListItem({super.key, required this.order});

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
                    order.poNumber,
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
                order.supplier.name,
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

  Widget _buildStatusBadge(BuildContext context, PurchaseOrderStatus status) {
    Color color;
    switch (status) {
      case PurchaseOrderStatus.draft:
        color = Colors.grey;
        break;
      case PurchaseOrderStatus.ordered:
        color = Colors.blue;
        break;
      case PurchaseOrderStatus.received:
        color = Colors.green;
        break;
      case PurchaseOrderStatus.cancelled:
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
