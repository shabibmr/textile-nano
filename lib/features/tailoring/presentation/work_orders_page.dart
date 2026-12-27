import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/api_work_order_repository.dart';
import '../domain/work_order.dart';
import 'work_order_detail_page.dart';
import 'work_order_form_page.dart';
import 'work_order_widgets.dart';

const _statuses = ['Draft', 'Started', 'Completed', 'Delivered', 'Cancelled'];

/// The list of tailor work orders.
class WorkOrdersPage extends StatefulWidget {
  const WorkOrdersPage({super.key, this.repository});

  /// Defaults to the server.
  final WorkOrderRepository? repository;

  @override
  State<WorkOrdersPage> createState() => _WorkOrdersPageState();
}

class _WorkOrdersPageState extends State<WorkOrdersPage> {
  late final WorkOrderRepository _repository =
      widget.repository ?? ApiWorkOrderRepository(context.read<Dio>());

  List<WorkOrder>? _orders;
  WorkOrderLookups? _lookups;
  String? _error;
  String? _status;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final (orders, lookups) = await (
        _repository.list(),
        _repository.lookups(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _orders = orders.reversed.toList();
        _lookups = lookups;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = workOrderError(error));
    }
  }

  Future<void> _newOrder() async {
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => WorkOrderFormPage(repository: _repository),
      ),
    );
    if (saved ?? false) await _load();
  }

  Future<void> _open(WorkOrder order) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            WorkOrderDetailPage(repository: _repository, orderId: order.id),
      ),
    );
    // Its status or money may have changed.
    if (mounted) await _load();
  }

  List<WorkOrder> _visible(List<WorkOrder> orders, WorkOrderLookups lookups) {
    final search = _search.trim().toLowerCase();
    return [
      for (final order in orders)
        if ((_status == null || order.status == _status) &&
            (search.isEmpty ||
                order.voucherNo.toLowerCase().contains(search) ||
                WorkOrderLookups.nameOf(
                  lookups.customers,
                  order.customerContactId,
                ).toLowerCase().contains(search)))
          order,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final orders = _orders;
    final lookups = _lookups;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Work orders',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(
                width: 240,
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search number or customer',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _search = value),
                ),
              ),
              DropdownButton<String?>(
                value: _status,
                items: [
                  const DropdownMenuItem(child: Text('All statuses')),
                  for (final status in _statuses)
                    DropdownMenuItem(value: status, child: Text(status)),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh',
                onPressed: _load,
              ),
              FilledButton.icon(
                onPressed: _newOrder,
                icon: const Icon(Icons.add),
                label: const Text('New order'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_error != null)
            ErrorLine(_error!)
          else if (orders == null || lookups == null)
            const Center(child: CircularProgressIndicator())
          else
            Expanded(child: _table(_visible(orders, lookups), lookups)),
        ],
      ),
    );
  }

  Widget _table(List<WorkOrder> orders, WorkOrderLookups lookups) {
    if (orders.isEmpty) {
      return const Center(child: Text('No work orders to show.'));
    }
    final today = isoDay(DateTime.now());
    final overdue = TextStyle(color: Theme.of(context).colorScheme.error);
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columns: const [
            DataColumn(label: Text('Order')),
            DataColumn(label: Text('Customer')),
            DataColumn(label: Text('Tailor')),
            DataColumn(label: Text('Item')),
            DataColumn(label: Text('Delivery')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Customer due'), numeric: true),
            DataColumn(label: Text('Tailor due'), numeric: true),
          ],
          rows: [
            for (final order in orders)
              DataRow(
                onSelectChanged: (_) => _open(order),
                cells: [
                  DataCell(Text(order.voucherNo)),
                  DataCell(
                    Text(
                      WorkOrderLookups.nameOf(
                        lookups.customers,
                        order.customerContactId,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      WorkOrderLookups.nameOf(
                        lookups.tailors,
                        order.tailorContactId,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      WorkOrderLookups.nameOf(
                        lookups.items,
                        order.finishedItemId,
                      ),
                    ),
                  ),
                  DataCell(
                    order.isOverdue(today)
                        ? Text(
                            '${order.expectedDelivery} (overdue)',
                            style: overdue,
                          )
                        : Text(order.expectedDelivery),
                  ),
                  DataCell(Text(order.status)),
                  DataCell(Text(money(order.customerAmountDue))),
                  DataCell(Text(money(order.tailorAmountDue))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
