import 'package:flutter/material.dart';

import '../domain/measurements.dart';
import '../domain/work_order.dart';
import 'work_order_widgets.dart';

/// Creates a work order, or edits [order]. Closes with true once it is saved.
class WorkOrderFormPage extends StatefulWidget {
  const WorkOrderFormPage({required this.repository, this.order, super.key});

  final WorkOrderRepository repository;
  final WorkOrder? order;

  @override
  State<WorkOrderFormPage> createState() => _WorkOrderFormPageState();
}

class _MaterialRow {
  _MaterialRow({this.itemId, this.uomId, String quantity = ''})
    : quantity = TextEditingController(text: quantity);

  int? itemId;
  int? uomId;
  final TextEditingController quantity;
}

class _WorkOrderFormPageState extends State<WorkOrderFormPage> {
  final _form = GlobalKey<FormState>();
  final _date = TextEditingController();
  final _price = TextEditingController();
  final _rate = TextEditingController();
  final _materials = <_MaterialRow>[];
  final _lengths = <int, TextEditingController>{};

  WorkOrderLookups? _lookups;
  int? _branchId;
  int? _customerId;
  int? _customerLedgerId;
  int? _tailorId;
  int? _tailorLedgerId;
  int? _itemId;

  /// The measurement points of the item. An edit keeps the order's own.
  List<NamedOption> _points = const [];
  SavedMeasurement? _saved;
  bool _loadingPoints = false;
  bool _loadingSaved = false;
  String? _error;
  bool _saving = false;

  bool get _editing => widget.order != null;

  @override
  void initState() {
    super.initState();
    final order = widget.order;
    if (order != null) {
      _branchId = order.branchId;
      _customerId = order.customerContactId;
      _customerLedgerId = order.customerLedgerId;
      _tailorId = order.tailorContactId;
      _tailorLedgerId = order.tailorLedgerId;
      _itemId = order.finishedItemId;
      _date.text = order.expectedDelivery;
      _price.text = money(order.customerPrice);
      _rate.text = money(order.stitchingRate);
      _points = [
        for (final row in order.measurements)
          NamedOption(row.pointId, row.pointName),
      ];
      for (final row in order.measurements) {
        _lengths[row.pointId] = TextEditingController(text: money(row.length));
      }
      for (final row in order.materials) {
        _materials.add(
          _MaterialRow(
            itemId: row.itemId,
            uomId: row.uomId,
            quantity: '${row.quantity}',
          ),
        );
      }
    }
    _loadLookups();
  }

  @override
  void dispose() {
    _date.dispose();
    _price.dispose();
    _rate.dispose();
    for (final controller in _lengths.values) {
      controller.dispose();
    }
    for (final row in _materials) {
      row.quantity.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLookups() async {
    try {
      final lookups = await widget.repository.lookups();
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
        // One shop files every order under its one branch. The form does not ask.
        if (lookups.branches.isNotEmpty) {
          _branchId ??= lookups.branches.first.id;
        } else {
          _error = 'No branch is set up.';
        }
      });
    } catch (error) {
      if (mounted) setState(() => _error = workOrderError(error));
    }
  }

  int? _onlyLedger(int? contactId) {
    final ledgers = _lookups!.ledgersOf(contactId);
    return ledgers.length == 1 ? ledgers.single.id : null;
  }

  Future<void> _chooseCustomer(int? id) async {
    setState(() {
      _customerId = id;
      _customerLedgerId = _onlyLedger(id);
    });
    if (_editing || id == null) return;
    setState(() {
      _saved = null;
      _loadingSaved = true;
      _error = null;
    });
    _fillLengths();
    try {
      final saved = await widget.repository.latestMeasurement(id);
      // A later choice supersedes this answer.
      if (!mounted || _customerId != id) return;
      setState(() {
        _saved = saved;
        _loadingSaved = false;
      });
      _fillLengths();
    } catch (error) {
      if (!mounted || _customerId != id) return;
      setState(() {
        _loadingSaved = false;
        _error = workOrderError(error);
      });
    }
  }

  Future<void> _chooseItem(int? id) async {
    if (id == null) return;
    setState(() {
      _itemId = id;
      _points = const [];
      _loadingPoints = true;
      _error = null;
    });
    try {
      final points = await widget.repository.measurementPoints(id);
      if (!mounted || _itemId != id) return;
      for (final point in points) {
        _lengths.putIfAbsent(point.id, TextEditingController.new);
      }
      setState(() {
        _points = points;
        _loadingPoints = false;
      });
      _fillLengths();
    } catch (error) {
      if (!mounted || _itemId != id) return;
      // Without the points the order cannot be saved, so ask again.
      setState(() {
        _itemId = null;
        _loadingPoints = false;
        _error = workOrderError(error);
      });
    }
  }

  /// Replaces the lengths with the chosen customer's saved ones, in inches.
  void _fillLengths() {
    for (final point in _points) {
      final length = _saved?.micrometres[point.name.toLowerCase()];
      _lengths[point.id]!.text = length == null
          ? ''
          : money(length / MeasurementUnit.inch.micrometres);
    }
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date.text) ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null) _date.text = isoDay(picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_branchId == null) {
      setState(() => _error = 'No branch is set up.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = WorkOrderDraft(
      branchId: _branchId!,
      customerContactId: _customerId!,
      customerLedgerId: _customerLedgerId!,
      tailorContactId: _tailorId!,
      tailorLedgerId: _tailorLedgerId!,
      customerPrice: double.parse(_price.text.trim()),
      stitchingRate: double.parse(_rate.text.trim()),
      expectedDelivery: _date.text,
      finishedItemId: _itemId!,
      measurements: {
        for (final point in _points)
          point.id: _inches(_lengths[point.id]!.text)!,
      },
      materials: [
        for (final row in _materials)
          OrderMaterial(
            itemId: row.itemId!,
            uomId: row.uomId!,
            quantity: double.parse(row.quantity.text.trim()),
          ),
      ],
      customerMeasurementId: _saved?.id,
    );
    try {
      final order = widget.order;
      if (order == null) {
        await widget.repository.create(draft);
      } else {
        await widget.repository.update(order.id, draft);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = workOrderError(error);
      });
    }
  }

  /// Accepts fractions such as `40 1/8`. The server keeps two decimals.
  static double? _inches(String text) {
    final micrometres = parseMeasurement(text, MeasurementUnit.inch);
    if (micrometres == null) return null;
    final inches = double.parse(
      money(micrometres / MeasurementUnit.inch.micrometres),
    );
    return inches > 0 ? inches : null;
  }

  static String? _amount(String? value) {
    final amount = double.tryParse((value ?? '').trim());
    return amount != null && amount.isFinite && amount >= 0
        ? null
        : 'Enter an amount.';
  }

  @override
  Widget build(BuildContext context) {
    final lookups = _lookups;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing ? 'Edit ${widget.order!.voucherNo}' : 'New work order',
        ),
      ),
      body: lookups == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : ErrorLine(_error!),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _fields(lookups),
                ),
              ),
            ),
    );
  }

  List<Widget> _fields(WorkOrderLookups lookups) {
    final title = Theme.of(context).textTheme.titleMedium;
    return [
      Text('Parties', style: title),
      _row([
        _choice('Customer', lookups.customers, _customerId, _chooseCustomer),
        _choice(
          'Customer ledger',
          lookups.ledgersOf(_customerId),
          _customerLedgerId,
          (value) => setState(() => _customerLedgerId = value),
          key: ValueKey('customer-ledger-$_customerId'),
        ),
      ]),
      _row([
        _choice(
          'Tailor',
          lookups.tailors,
          _tailorId,
          (value) => setState(() {
            _tailorId = value;
            _tailorLedgerId = _onlyLedger(value);
          }),
        ),
        _choice(
          'Tailor ledger',
          lookups.ledgersOf(_tailorId),
          _tailorLedgerId,
          (value) => setState(() => _tailorLedgerId = value),
          key: ValueKey('tailor-ledger-$_tailorId'),
        ),
      ]),
      const SizedBox(height: 16),
      Text('Garment', style: title),
      _row([
        _choice(
          'Finished item',
          lookups.items,
          _itemId,
          _editing ? null : _chooseItem,
        ),
        TextFormField(
          controller: _date,
          enabled: !_editing,
          readOnly: true,
          onTap: _pickDate,
          decoration: const InputDecoration(labelText: 'Expected delivery'),
          validator: (value) => (value ?? '').isEmpty ? 'Choose a date.' : null,
        ),
      ]),
      _row([
        TextFormField(
          controller: _price,
          decoration: const InputDecoration(labelText: 'Customer price'),
          validator: _amount,
        ),
        TextFormField(
          controller: _rate,
          decoration: const InputDecoration(labelText: 'Stitching rate'),
          validator: _amount,
        ),
      ]),
      const SizedBox(height: 16),
      Text('Measurements (inches)', style: title),
      if (_loadingPoints)
        const LinearProgressIndicator()
      else if (_points.isEmpty)
        Text(
          _itemId == null
              ? 'Choose the finished item first.'
              : 'This item has no measurement points.',
        )
      else
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final point in _points)
              SizedBox(
                width: 160,
                child: TextFormField(
                  key: ValueKey('length-${point.id}'),
                  controller: _lengths[point.id],
                  decoration: InputDecoration(labelText: point.name),
                  validator: (value) =>
                      _inches(value ?? '') == null ? 'Enter a length.' : null,
                ),
              ),
          ],
        ),
      const SizedBox(height: 16),
      Text('Raw materials', style: title),
      for (final row in _materials)
        _row(key: ObjectKey(row), [
          _choice(
            'Material',
            lookups.items,
            row.itemId,
            (value) => row.itemId = value,
          ),
          _choice(
            'Unit',
            lookups.uoms,
            row.uomId,
            (value) => row.uomId = value,
          ),
          TextFormField(
            controller: row.quantity,
            decoration: InputDecoration(
              labelText: 'Quantity',
              suffixIcon: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove material',
                onPressed: () {
                  setState(() => _materials.remove(row));
                  // Disposed once its field has left the tree.
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => row.quantity.dispose(),
                  );
                },
              ),
            ),
            validator: (value) {
              final quantity = double.tryParse((value ?? '').trim());
              return quantity != null && quantity > 0 && quantity.isFinite
                  ? null
                  : 'Enter a quantity.';
            },
          ),
        ]),
      TextButton.icon(
        onPressed: () => setState(() => _materials.add(_MaterialRow())),
        icon: const Icon(Icons.add),
        label: const Text('Add material'),
      ),
      const SizedBox(height: 16),
      Text(
        _editing
            ? 'Changing the parties or amounts rewrites the posted sale and '
                  'tailor bill.'
            : 'Saving posts the sale and the tailor bill.',
      ),
      if (_error != null) ErrorLine(_error!),
      const SizedBox(height: 8),
      FilledButton(
        // The length and saved record must be known before saving.
        onPressed: _saving || _loadingPoints || _loadingSaved ? null : _save,
        child: const Text('Save'),
      ),
    ];
  }

  Widget _row(List<Widget> children, {Key? key}) => Padding(
    key: key,
    padding: const EdgeInsets.only(top: 8),
    child: Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final child in children) SizedBox(width: 280, child: child),
      ],
    ),
  );

  Widget _choice(
    String label,
    List<NamedOption> options,
    int? value,
    ValueChanged<int?>? onChanged, {
    Key? key,
  }) => DropdownButtonFormField<int>(
    key: key,
    // A saved choice that no longer exists is asked for again.
    initialValue: options.any((option) => option.id == value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final option in options)
        DropdownMenuItem(value: option.id, child: Text(option.name)),
    ],
    onChanged: onChanged,
    validator: (value) => value == null ? 'Required.' : null,
  );
}
