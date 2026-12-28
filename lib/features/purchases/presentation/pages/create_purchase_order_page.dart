import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../features/contacts/domain/entities/contact.dart';
import '../../../../features/contacts/presentation/bloc/contact_bloc.dart';
import '../../../../features/inventory/domain/entities/product.dart';
import '../../../../features/inventory/presentation/bloc/inventory_bloc.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/purchase_bloc.dart';
import '../bloc/purchase_event.dart';
import '../bloc/purchase_state.dart';

class CreatePurchaseOrderPage extends StatefulWidget {
  const CreatePurchaseOrderPage({super.key});

  @override
  State<CreatePurchaseOrderPage> createState() =>
      CreatePurchaseOrderPageState();
}

class CreatePurchaseOrderPageState extends State<CreatePurchaseOrderPage> {
  final _formKey = GlobalKey<FormState>();
  final _poNumberController = TextEditingController(
    text: 'PO-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}',
  );
  final _remarksController = TextEditingController();

  Contact? _selectedSupplier;
  final List<PurchaseOrderItem> _items = [];
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Pre-load suppliers and products
    context.read<ContactBloc>().add(const LoadContactsEvent());
    context.read<InventoryBloc>().add(const LoadInventoryEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PurchaseBloc, PurchaseState>(
      listener: (context, state) {
        if (state is PurchaseSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.pop(context);
        } else if (state is PurchaseError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildSectionTitle(context, 'General Information'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _poNumberController,
              decoration: const InputDecoration(
                labelText: 'PO Number',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _buildDatePicker(context),
            const SizedBox(height: 16),
            _buildSupplierDropdown(context),
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Order Items'),
            const SizedBox(height: 16),
            ..._items.asMap().entries.map(
              (entry) => _buildItemTile(context, entry.key, entry.value),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _addProductDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 32),
            _buildOrderSummary(context),
            const SizedBox(height: 16),
            TextFormField(
              controller: _remarksController,
              decoration: const InputDecoration(
                labelText: 'Remarks',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void save() {
    _submitForm();
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Order Date',
          border: OutlineInputBorder(),
        ),
        child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
      ),
    );
  }

  Widget _buildSupplierDropdown(BuildContext context) {
    return BlocBuilder<ContactBloc, ContactState>(
      builder: (context, state) {
        if (state is ContactLoaded) {
          final suppliers = state.suppliers;
          return DropdownButtonFormField<Contact>(
            initialValue: _selectedSupplier,
            decoration: const InputDecoration(
              labelText: 'Select Supplier',
              border: OutlineInputBorder(),
            ),
            items: suppliers
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
            onChanged: (v) => setState(() => _selectedSupplier = v),
            validator: (v) => v == null ? 'Select a supplier' : null,
          );
        }
        return const Center(child: LinearProgressIndicator());
      },
    );
  }

  Widget _buildItemTile(
    BuildContext context,
    int index,
    PurchaseOrderItem item,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item.product.name),
        subtitle: Text(
          '${item.quantity} x ${Helpers.formatCurrency(item.unitCost)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Helpers.formatCurrency(item.subtotal),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => setState(() => _items.removeAt(index)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    final subtotal = _items.fold(0.0, (sum, item) => sum + item.subtotal);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [const Text('Total Items'), Text('${_items.length}')],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                Helpers.formatCurrency(subtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addProductDialog(BuildContext context) {
    // The dialog opens above this form's providers, so it can't look them up.
    final inventoryBloc = context.read<InventoryBloc>();
    showDialog(
      context: context,
      builder: (diagContext) => BlocBuilder<InventoryBloc, InventoryState>(
        bloc: inventoryBloc,
        builder: (context, state) {
          if (state is InventoryLoaded) {
            final products = state.products;
            return _AddProductDialog(
              products: products,
              onAdd: (product, qty, cost) {
                setState(() {
                  _items.add(
                    PurchaseOrderItem(
                      id: const Uuid().v4(),
                      product: product,
                      quantity: qty,
                      unitCost: cost,
                    ),
                  );
                });
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_items.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Add at least one item')));
        return;
      }

      final order = PurchaseOrder(
        id: const Uuid().v4(),
        poNumber: _poNumberController.text,
        supplier: _selectedSupplier!,
        orderDate: _selectedDate,
        items: List.from(_items),
        status: PurchaseOrderStatus.ordered,
        remarks: _remarksController.text,
      );

      context.read<PurchaseBloc>().add(CreatePurchaseOrderEvent(order));
    }
  }
}

class _AddProductDialog extends StatefulWidget {
  final List<Product> products;
  final Function(Product, double, double) onAdd;

  const _AddProductDialog({required this.products, required this.onAdd});

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  Product? _selectedProduct;
  final _qtyController = TextEditingController(text: '1');
  final _costController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Product'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Product>(
            initialValue: _selectedProduct,
            decoration: const InputDecoration(labelText: 'Product'),
            items: widget.products
                .map(
                  (p) => DropdownMenuItem(
                    value: p,
                    // The server refuses an order line without a unit.
                    enabled: p.defaultUom != null,
                    child: Text(
                      p.defaultUom == null
                          ? '${p.name} (set its UOM first)'
                          : '${p.name} (${p.stockLabel})',
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedProduct = v;
                if (v != null) {
                  _costController.text = (v.standardCost ?? 0.0).toString();
                }
              });
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _qtyController,
            decoration: const InputDecoration(labelText: 'Quantity'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _costController,
            decoration: const InputDecoration(labelText: 'Unit Cost'),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (_selectedProduct != null) {
              widget.onAdd(
                _selectedProduct!,
                double.tryParse(_qtyController.text) ?? 1.0,
                double.tryParse(_costController.text) ??
                    (_selectedProduct!.standardCost ?? 0.0),
              );
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
