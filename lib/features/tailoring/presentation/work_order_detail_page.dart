import 'package:flutter/material.dart';

import '../domain/kandoora_style.dart';
import '../domain/work_order.dart';
import 'work_order_form_page.dart';
import 'work_order_widgets.dart';

const _statusActions = {
  'Started': 'Start',
  'Completed': 'Complete',
  'Delivered': 'Deliver',
};

/// One work order with its status actions, measurements and money.
class WorkOrderDetailPage extends StatefulWidget {
  const WorkOrderDetailPage({
    required this.repository,
    required this.orderId,
    super.key,
  });

  final WorkOrderRepository repository;
  final int orderId;

  @override
  State<WorkOrderDetailPage> createState() => _WorkOrderDetailPageState();
}

class _WorkOrderDetailPageState extends State<WorkOrderDetailPage> {
  WorkOrder? _order;
  WorkOrderLookups? _lookups;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final (order, lookups) = await (
        widget.repository.get(widget.orderId),
        widget.repository.lookups(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _order = order;
        _lookups = lookups;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = workOrderError(error));
    }
  }

  Future<void> _move(String status) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.changeStatus(widget.orderId, status);
      await _load();
    } catch (error) {
      if (mounted) setState(() => _error = workOrderError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmCancel(WorkOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel ${order.voucherNo}?'),
        content: Text(
          'This also cancels its sales voucher ${order.voucherNo}-S and '
          'purchase voucher ${order.voucherNo}-P. Money already received or '
          'paid stays on the ledgers. A cancelled order cannot be reopened.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _move('Cancelled');
  }

  Future<void> _takeMoney(
    String title,
    Future<void> Function(int, MoneyEntry) save,
  ) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _MoneyDialog(
        title: title,
        ledgers: _lookups!.cashAndBank,
        onSave: (entry) => save(widget.orderId, entry),
      ),
    );
    if (saved ?? false) await _load();
  }

  Future<void> _edit(WorkOrder order) async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) =>
            WorkOrderFormPage(repository: widget.repository, order: order),
      ),
    );
    if (saved ?? false) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final lookups = _lookups;
    return Scaffold(
      appBar: AppBar(title: Text(order?.voucherNo ?? 'Work order')),
      body: order == null || lookups == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : ErrorLine(_error!),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _content(order, lookups),
              ),
            ),
    );
  }

  List<Widget> _content(WorkOrder order, WorkOrderLookups lookups) {
    final next = order.nextStatus;
    final points = {
      for (final row in order.measurements) row.pointId: row.pointName,
    };
    return [
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          Chip(label: Text(order.status)),
          if (next != null)
            FilledButton(
              onPressed: _busy ? null : () => _move(next),
              child: Text(_statusActions[next]!),
            ),
          if (!order.isClosed)
            OutlinedButton(
              onPressed: _busy ? null : () => _edit(order),
              child: const Text('Edit'),
            ),
          if (!order.isCancelled) ...[
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () =>
                        _takeMoney('Add advance', widget.repository.addAdvance),
              child: const Text('Add advance'),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _takeMoney(
                      'Pay tailor',
                      widget.repository.addTailorPayment,
                    ),
              child: const Text('Pay tailor'),
            ),
          ],
          if (!order.isClosed)
            TextButton(
              onPressed: _busy ? null : () => _confirmCancel(order),
              child: const Text('Cancel order'),
            ),
        ],
      ),
      if (_error != null) ErrorLine(_error!),
      _Section('Order', [
        _line(
          'Customer',
          WorkOrderLookups.nameOf(lookups.customers, order.customerContactId),
        ),
        _line(
          'Tailor',
          WorkOrderLookups.nameOf(lookups.tailors, order.tailorContactId),
        ),
        _line(
          'Finished item',
          WorkOrderLookups.nameOf(lookups.items, order.finishedItemId),
        ),
        _line('Expected delivery', order.expectedDelivery),
        _line('Customer price', money(order.customerPrice)),
        _line('Stitching rate', money(order.stitchingRate)),
        _line('Customer amount due', _due(order.customerAmountDue, 'customer')),
        _line('Tailor amount due', _due(order.tailorAmountDue, 'tailor')),
      ]),
      _Section('Measurements (inches)', [
        if (points.isEmpty) const Text('None recorded.'),
        for (final row in order.measurements)
          _line(row.pointName, money(row.length)),
      ]),
      if (order.source case final source?) _source(source),
      _Section('Raw materials', [
        if (order.materials.isEmpty) const Text('None listed.'),
        for (final row in order.materials)
          _line(
            WorkOrderLookups.nameOf(lookups.items, row.itemId),
            '${row.quantity} '
            '${WorkOrderLookups.nameOf(lookups.uoms, row.uomId)}',
          ),
      ]),
      _Section('Advances from customer', _history(order.advances)),
      _Section('Payments to tailor', _history(order.tailorPayments)),
    ];
  }

  Widget _source(MeasurementSource source) {
    final styles = [
      for (final option in KandooraStyleOption.values)
        if (source.style[option.group.id] == option.id)
          _line(option.group.label, option.label),
    ];
    return _Section('From the saved measurement', [
      _line('Measured on', source.measuredOn.split('T').first),
      ...styles,
      if (source.services.isNotEmpty)
        _line('Stitching', source.services.join(', ')),
      if (source.notes.isNotEmpty) _line('Notes', source.notes),
    ]);
  }

  List<Widget> _history(List<MoneyRecord> records) => [
    if (records.isEmpty) const Text('None yet.'),
    for (final record in records)
      _line(
        '${record.date}  ${record.voucherNo}',
        record.isCancelled
            ? '${money(record.amount)} (cancelled)'
            : money(record.amount),
      ),
  ];

  /// A negative amount due is money held in the party's favour.
  String _due(double amount, String party) =>
      amount < 0 ? '${money(-amount)} credit to the $party' : money(amount);

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 220, child: Text(label)),
        Expanded(child: Text(value)),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

/// Records one advance or tailor payment. Closes with true once it is saved.
class _MoneyDialog extends StatefulWidget {
  const _MoneyDialog({
    required this.title,
    required this.ledgers,
    required this.onSave,
  });

  final String title;
  final List<LedgerOption> ledgers;
  final Future<void> Function(MoneyEntry entry) onSave;

  @override
  State<_MoneyDialog> createState() => _MoneyDialogState();
}

class _MoneyDialogState extends State<_MoneyDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _voucherNo = TextEditingController();
  late final _date = TextEditingController(text: isoDay(DateTime.now()));
  late int? _ledgerId = widget.ledgers.length == 1
      ? widget.ledgers.single.id
      : null;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _voucherNo.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) _date.text = isoDay(picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        MoneyEntry(
          amount: double.parse(_amount.text.trim()),
          date: _date.text,
          voucherNo: _voucherNo.text.trim(),
          cashLedgerId: _ledgerId!,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = workOrderError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 360,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amount,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Amount'),
                validator: (value) {
                  final amount = double.tryParse((value ?? '').trim());
                  return amount != null && amount >= 0.01 && amount.isFinite
                      ? null
                      : 'Enter an amount above zero.';
                },
              ),
              TextFormField(
                controller: _date,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(labelText: 'Date'),
              ),
              TextFormField(
                controller: _voucherNo,
                decoration: const InputDecoration(labelText: 'Voucher number'),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter a voucher number.'
                    : null,
              ),
              DropdownButtonFormField<int>(
                initialValue: _ledgerId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Cash or bank ledger',
                ),
                items: [
                  for (final ledger in widget.ledgers)
                    DropdownMenuItem(
                      value: ledger.id,
                      child: Text(ledger.name),
                    ),
                ],
                onChanged: (value) => _ledgerId = value,
                validator: (value) => value == null ? 'Choose a ledger.' : null,
              ),
              if (_error != null) ErrorLine(_error!),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context, false),
        child: const Text('Close'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}
