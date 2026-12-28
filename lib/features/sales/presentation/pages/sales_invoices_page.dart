import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/sales_bloc.dart';
import '../../domain/entities/sales_invoice.dart';
import 'create_sales_invoice_page.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/popup_editor.dart';

// Needed for dependency injections in the popup
import '../../../contacts/presentation/bloc/contact_bloc.dart';
import '../../../contacts/domain/repositories/contact_repository.dart';
import '../../../contacts/domain/usecases/contact_usecases.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../../inventory/domain/repositories/inventory_repository.dart';
import '../../../inventory/domain/usecases/item_usecases.dart';
import '../../../inventory/domain/usecases/uom_usecases.dart';
import '../../../inventory/domain/usecases/brand_usecases.dart';
import '../../../inventory/domain/usecases/category_usecases.dart';
import '../../../inventory/domain/usecases/group_usecases.dart';
import '../../../inventory/domain/usecases/tax_usecases.dart';
import '../../../inventory/domain/usecases/godown_usecases.dart';

class SalesInvoicesPage extends StatefulWidget {
  const SalesInvoicesPage({super.key});

  @override
  State<SalesInvoicesPage> createState() => _SalesInvoicesPageState();
}

class _SalesInvoicesPageState extends State<SalesInvoicesPage> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<SalesBloc, SalesState>(
          builder: (context, state) {
            // Note: SalesBloc might handle both Orders and Invoices, so state could be relevant to either.
            // But usually we check for the specific state type.
            if (state is SalesLoading) {
              return const Expanded(
                child: Center(child: CircularProgressIndicator()),
              );
            } else if (state is SalesError) {
              return Expanded(child: Center(child: Text(state.message)));
            } else if (state is SalesInvoicesLoaded) {
              if (state.invoices.isEmpty) {
                return const Expanded(
                  child: Center(child: Text('No Sales Invoices found')),
                );
              }
              return Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.invoices.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return SalesInvoiceListItem(invoice: state.invoices[index]);
                  },
                ),
              );
            }
            // If the state is something else (like SalesOrdersLoaded), we might want to check
            // if we have cached invoices or just show loading/empty.
            // Ideally, the Bloc should hold separate states or a combined state.
            // Given the current Bloc implementation, it seems to emit separate states.
            // This suggests that switching tabs might need to re-trigger load event.
            // For now, let's assume valid flow.
            return const SizedBox.shrink();
          },
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.bottomRight,
            child: FloatingActionButton.extended(
              onPressed: () => _showCreateInvoiceDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Invoice'),
            ),
          ),
        ),
      ],
    );
  }

  void _showCreateInvoiceDialog(BuildContext context) {
    final invoiceKey = GlobalKey<CreateSalesInvoicePageState>();
    PopupEditor.show(
      context: context,
      title: 'Create Sales Invoice',
      onSave: () => invoiceKey.currentState?.save(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<SalesBloc>()),
          // Contact Bloc for Customer Selection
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
          // Inventory Bloc for Item Selection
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
        child: CreateSalesInvoicePage(key: invoiceKey),
      ),
    );
  }
}

class SalesInvoiceListItem extends StatelessWidget {
  final SalesInvoice invoice;
  const SalesInvoiceListItem({super.key, required this.invoice});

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
          // TODO: Navigate to Invoice Details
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
                    invoice.voucherNo,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  _buildStatusBadge(context, invoice.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                invoice.customer.name,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateFormat.format(invoice.voucherDate),
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    Helpers.formatCurrency(invoice.totalAmount),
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

  Widget _buildStatusBadge(BuildContext context, SalesInvoiceStatus status) {
    Color color;
    switch (status) {
      case SalesInvoiceStatus.draft:
        color = Colors.grey;
        break;
      case SalesInvoiceStatus.posted:
        color = Colors.green;
        break;
      case SalesInvoiceStatus.cancelled:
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
