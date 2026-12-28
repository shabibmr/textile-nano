import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/helpers.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../../contacts/presentation/bloc/contact_bloc.dart';
import '../../../inventory/domain/entities/item.dart';
import '../../../inventory/domain/entities/godown.dart';
import '../../../inventory/domain/entities/uom.dart';
import '../../../inventory/presentation/bloc/inventory_bloc.dart';
import '../../domain/entities/sales_invoice.dart';
import '../bloc/sales_bloc.dart';

class CreateSalesInvoicePage extends StatefulWidget {
  const CreateSalesInvoicePage({super.key});

  @override
  State<CreateSalesInvoicePage> createState() => CreateSalesInvoicePageState();
}

class CreateSalesInvoicePageState extends State<CreateSalesInvoicePage> {
  final _formKey = GlobalKey<FormState>();
  final _voucherNoController = TextEditingController(
    text: 'INV-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}',
  );
  final _narrationController = TextEditingController();

  Contact? _selectedCustomer;
  final List<SalesInvoiceItem> _items = [];
  DateTime _selectedDate = DateTime.now();
  Godown? _defaultGodown;

  // Totals
  double _subTotal = 0.0;
  double _taxTotal = 0.0;
  double _discountTotal = 0.0;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    context.read<ContactBloc>().add(const LoadContactsEvent());
    context.read<InventoryBloc>().add(const LoadInventoryEvent());
  }

  void _calculateTotals() {
    double sub = 0.0;
    double tax = 0.0;
    double disc = 0.0;

    for (var item in _items) {
      sub += item.grossAmount;
      tax += item.taxAmount;
      disc += item.discountAmount;
    }

    setState(() {
      _subTotal = sub;
      _taxTotal = tax;
      _discountTotal = disc;
      _totalAmount = sub - disc + tax;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SalesBloc, SalesState>(
      listener: (context, state) {
        if (state is SalesOperationSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.pop(context);
        } else if (state is SalesError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildSectionTitle(context, 'Invoice Information'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _voucherNoController,
              decoration: const InputDecoration(
                labelText: 'Voucher Number',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _buildDatePicker(context),
            const SizedBox(height: 16),
            _buildCustomerDropdown(context),
            const SizedBox(height: 16),
            _buildGodownDropdown(context), // Default Godown
            const SizedBox(height: 32),
            _buildSectionTitle(context, 'Invoice Items'),
            const SizedBox(height: 16),
            ..._items.asMap().entries.map(
              (entry) => _buildItemTile(context, entry.key, entry.value),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _addItemDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 32),
            _buildInvoiceSummary(context),
            const SizedBox(height: 16),
            TextFormField(
              controller: _narrationController,
              decoration: const InputDecoration(
                labelText: 'Narration',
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
          labelText: 'Voucher Date',
          border: OutlineInputBorder(),
        ),
        child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
      ),
    );
  }

  Widget _buildCustomerDropdown(BuildContext context) {
    return BlocBuilder<ContactBloc, ContactState>(
      builder: (context, state) {
        if (state is ContactLoaded) {
          return DropdownButtonFormField<Contact>(
            initialValue: _selectedCustomer,
            decoration: const InputDecoration(
              labelText: 'Select Customer',
              border: OutlineInputBorder(),
            ),
            items: state.customers
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                .toList(),
            onChanged: (v) => setState(() => _selectedCustomer = v),
            validator: (v) => v == null ? 'Select a customer' : null,
          );
        }
        return const Center(child: LinearProgressIndicator());
      },
    );
  }

  Widget _buildGodownDropdown(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
      builder: (context, state) {
        if (state is InventoryLoaded) {
          // If no default godown selected yet, try to select first one
          if (_defaultGodown == null && state.godowns.isNotEmpty) {
            // We don't setState here to avoid rebuild loops, simple init logic if needed
            // but user should select explicitly or we use first as default visual
          }

          return DropdownButtonFormField<Godown>(
            initialValue: _defaultGodown,
            decoration: const InputDecoration(
              labelText: 'Default Godown (Optional)',
              border: OutlineInputBorder(),
            ),
            items: state.godowns
                .map(
                  (g) => DropdownMenuItem(
                    value: g,
                    child: Text(g.godownName ?? 'Unnamed Godown'),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _defaultGodown = v),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildItemTile(
    BuildContext context,
    int index,
    SalesInvoiceItem item,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item.item.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.quantity} ${item.uom.name} x ${Helpers.formatCurrency(item.rate)}',
            ),
            if (item.godown.godownName?.isNotEmpty ?? false)
              Text('Godown: ${item.godown.godownName ?? ""}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Helpers.formatCurrency(item.netAmount),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Tax: ${item.taxAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                setState(() {
                  _items.removeAt(index);
                  _calculateTotals();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', _subTotal),
          const SizedBox(height: 4),
          _summaryRow('Discount', _discountTotal, isNegative: true),
          const SizedBox(height: 4),
          _summaryRow('Tax', _taxTotal),
          const Divider(),
          _summaryRow('Grand Total', _totalAmount, isBold: true, fontSize: 18),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    double amount, {
    bool isBold = false,
    double fontSize = 14,
    bool isNegative = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: fontSize,
          ),
        ),
        Text(
          '${isNegative ? "-" : ""}${Helpers.formatCurrency(amount)}',
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: fontSize,
            color: isBold ? Colors.blue : null,
          ),
        ),
      ],
    );
  }

  void _addItemDialog(BuildContext context) {
    // The dialog opens above this form's providers, so it can't look them up.
    final inventoryBloc = context.read<InventoryBloc>();
    showDialog(
      context: context,
      builder: (diagContext) => BlocBuilder<InventoryBloc, InventoryState>(
        bloc: inventoryBloc,
        builder: (context, state) {
          if (state is InventoryLoaded) {
            return _AddItemDialog(
              inventoryState: state,
              defaultGodown: _defaultGodown,
              onAdd: (item) {
                setState(() {
                  _items.add(item);
                  _calculateTotals();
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

      final invoice = SalesInvoice(
        id: const Uuid().v4(),
        voucherNo: _voucherNoController.text,
        voucherDate: _selectedDate,
        customer: _selectedCustomer!,
        items: List.from(_items),
        status: SalesInvoiceStatus.draft,
        totalAmount: _totalAmount,
        subTotal: _subTotal,
        taxTotal: _taxTotal,
        discountTotal: _discountTotal,
        branchId: 1, // Logic to get current branch
        fiscalYear: '', // The repository sends the active year
        narration: _narrationController.text,
        defaultGodown: _defaultGodown,
        createdOn: DateTime.now(),
        createdBy: 1, // Logic to get current user
      );

      context.read<SalesBloc>().add(CreateSalesInvoiceEvent(invoice));
    }
  }
}

class _AddItemDialog extends StatefulWidget {
  final InventoryLoaded inventoryState;
  final Godown? defaultGodown;
  final Function(SalesInvoiceItem) onAdd;

  const _AddItemDialog({
    required this.inventoryState,
    this.defaultGodown,
    required this.onAdd,
  });

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  Item? _selectedItem;
  Godown? _selectedGodown;
  Uom? _selectedUom;
  final _qtyController = TextEditingController(text: '1');
  final _rateController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _taxController = TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    _selectedGodown = widget.defaultGodown;
    if (_selectedGodown == null && widget.inventoryState.godowns.isNotEmpty) {
      _selectedGodown = widget.inventoryState.godowns.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Item'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<Item>(
              initialValue: _selectedItem,
              decoration: const InputDecoration(labelText: 'Item'),
              items: widget.inventoryState.products
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text('${i.name} (${i.stockLabel})'),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _selectedItem = v;
                  if (v != null) {
                    _rateController.text = (v.defaultPrice ?? 0.0).toString();
                    _selectedUom = v.defaultUom;
                    if (_selectedUom == null &&
                        widget.inventoryState.uoms.isNotEmpty) {
                      _selectedUom = widget.inventoryState.uoms.first;
                    }
                    // Auto-fill tax if available
                    // if (v.tax != null) _taxController.text = v.tax!.rate.toString();
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<Uom>(
                    initialValue: _selectedUom,
                    decoration: const InputDecoration(labelText: 'UOM'),
                    items: widget.inventoryState.uoms
                        .map(
                          (u) =>
                              DropdownMenuItem(value: u, child: Text(u.name)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedUom = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Godown>(
              initialValue: _selectedGodown,
              decoration: const InputDecoration(labelText: 'Godown'),
              items: widget.inventoryState.godowns
                  .map(
                    (g) => DropdownMenuItem(
                      value: g,
                      child: Text(g.godownName ?? 'Unnamed Godown'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedGodown = v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rateController,
              decoration: const InputDecoration(labelText: 'Rate'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _discountController,
                    decoration: const InputDecoration(labelText: 'Discount %'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _taxController,
                    decoration: const InputDecoration(labelText: 'Tax %'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _addItem, child: const Text('Add')),
      ],
    );
  }

  void _addItem() {
    if (_selectedItem != null &&
        _selectedUom != null &&
        _selectedGodown != null) {
      final qty = double.tryParse(_qtyController.text) ?? 1.0;
      final rate = double.tryParse(_rateController.text) ?? 0.0;
      final discPerc = double.tryParse(_discountController.text) ?? 0.0;
      final taxPerc = double.tryParse(_taxController.text) ?? 0.0;

      final gross = qty * rate;
      final discAmt = gross * (discPerc / 100);
      final taxAmt = (gross - discAmt) * (taxPerc / 100);
      final net = gross - discAmt + taxAmt;

      final newItem = SalesInvoiceItem(
        id: const Uuid().v4(),
        item: _selectedItem!,
        quantity: qty,
        rate: rate,
        grossAmount: gross,
        discountPercent: discPerc,
        discountAmount: discAmt,
        taxPercent: taxPerc,
        taxAmount: taxAmt,
        netAmount: net,
        godown: _selectedGodown!,
        uom: _selectedUom!,
      );

      widget.onAdd(newItem);
      Navigator.pop(context);
    }
  }
}
