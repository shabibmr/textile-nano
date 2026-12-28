import 'dart:async';

import 'package:dio/dio.dart';

import '../domain/work_order.dart';

class ApiWorkOrderRepository implements WorkOrderRepository {
  ApiWorkOrderRepository(this._dio);

  final Dio _dio;

  static const _path = '/transactions/tailor-work-orders';

  @override
  Future<List<WorkOrder>> list() => _guard(() async {
    final response = await _dio.get(_path);
    return [for (final row in response.data as List) _order(_map(row))];
  });

  @override
  Future<WorkOrder> get(int id) => _guard(() async {
    final response = await _dio.get('$_path/$id');
    return _order(_map(response.data));
  });

  @override
  Future<WorkOrderLookups> lookups() => _guard(() async {
    final (branches, contacts, items, uoms, ledgers) = await (
      _rows('/branches'),
      _rows('/contacts'),
      _rows('/items'),
      _rows('/uoms'),
      _rows('/ledgers'),
    ).wait;
    List<NamedOption> party(String type) => [
      for (final row in contacts)
        if (row['contact_type'] == type || row['contact_type'] == 'Both')
          NamedOption(row['contact_id'] as int, '${row['contact_name'] ?? ''}'),
    ];
    return WorkOrderLookups(
      // Branches and units answer in camelCase, the rest in column names.
      branches: [
        for (final row in branches)
          NamedOption(row['branchId'] as int, '${row['branchName'] ?? ''}'),
      ],
      customers: party('Customer'),
      tailors: party('Vendor'),
      items: [
        for (final row in items)
          NamedOption(row['item_id'] as int, '${row['item_name'] ?? ''}'),
      ],
      uoms: [
        for (final row in uoms)
          NamedOption(row['uomId'] as int, '${row['uomName'] ?? ''}'),
      ],
      ledgers: [
        for (final row in ledgers)
          LedgerOption(
            row['ledger_id'] as int,
            '${row['ledger_name'] ?? ''}',
            contactId: row['contact_id'] as int?,
            isCashOrBank:
                _flag(row['is_cash_account']) || _flag(row['is_bank_account']),
          ),
      ],
    );
  });

  @override
  Future<List<NamedOption>> measurementPoints(int itemId) => _guard(() async {
    return [
      for (final row in await _rows('/items/$itemId/measurement-points'))
        NamedOption(row['point_id'] as int, '${row['point_name']}'.trim()),
    ];
  });

  @override
  Future<SavedMeasurement?> latestMeasurement(int customerContactId) =>
      _guard(() async {
        // Newest first.
        final rows = await _rows('/contacts/$customerContactId/measurements');
        if (rows.isEmpty) return null;
        return SavedMeasurement(
          id: rows.first['id'] as String,
          micrometres: {
            for (final value in rows.first['values'] as List)
              '${value['label']}'.trim().toLowerCase():
                  value['micrometres'] as int,
          },
        );
      });

  @override
  Future<void> create(WorkOrderDraft draft) => _guard(() async {
    await _dio.post(
      _path,
      data: {
        ..._changes(draft),
        'branch_id': draft.branchId,
        'finished_item_id': draft.finishedItemId,
        'expected_delivery': draft.expectedDelivery,
        if (draft.customerMeasurementId != null)
          'customer_measurement_id': draft.customerMeasurementId,
      },
    );
  });

  @override
  Future<void> update(int id, WorkOrderDraft draft) => _guard(() async {
    await _dio.put('$_path/$id', data: _changes(draft));
  });

  @override
  Future<void> changeStatus(int id, String status) => _guard(() async {
    await _dio.post('$_path/$id/status', data: {'status': status});
  });

  @override
  Future<void> addAdvance(int id, MoneyEntry entry) =>
      _money('$_path/$id/advances', entry);

  @override
  Future<void> addTailorPayment(int id, MoneyEntry entry) =>
      _money('$_path/$id/payments', entry);

  Future<void> _money(String path, MoneyEntry entry) => _guard(() async {
    await _dio.post(
      path,
      data: {
        'amount': entry.amount,
        'date': entry.date,
        'voucher_number': entry.voucherNo,
        'cash_ledger_id': entry.cashLedgerId,
      },
    );
  });

  /// The fields that can be set on create and changed afterwards.
  Map<String, dynamic> _changes(WorkOrderDraft draft) => {
    'customer_contact_id': draft.customerContactId,
    'customer_ledger_id': draft.customerLedgerId,
    'tailor_contact_id': draft.tailorContactId,
    'tailor_ledger_id': draft.tailorLedgerId,
    'customer_price': draft.customerPrice,
    'stitching_rate': draft.stitchingRate,
    'measurements': [
      for (final entry in draft.measurements.entries)
        {'point_id': entry.key, 'length': entry.value},
    ],
    'raw_materials': [
      for (final row in draft.materials)
        {'item_id': row.itemId, 'uom_id': row.uomId, 'quantity': row.quantity},
    ],
  };

  Future<List<Map<String, dynamic>>> _rows(String path) async {
    final response = await _dio.get(path);
    return [for (final row in response.data as List) _map(row)];
  }

  static Map<String, dynamic> _map(Object? row) =>
      Map<String, dynamic>.from(row as Map);

  static bool _flag(Object? value) => value == true || value == 1;

  static double _number(Object? value) => double.parse('$value');

  static Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _failure(error);
    } on ParallelWaitError<Object?, Object?> catch (error) {
      // lookups() waits on several requests; report the first that failed.
      final errors = error.errors;
      if (errors
          is (
            AsyncError?,
            AsyncError?,
            AsyncError?,
            AsyncError?,
            AsyncError?,
          )) {
        final first =
            errors.$1 ?? errors.$2 ?? errors.$3 ?? errors.$4 ?? errors.$5;
        final cause = first?.error;
        if (cause is DioException) throw _failure(cause);
      }
      throw const WorkOrderException('Could not load the lists.');
    }
  }

  static WorkOrderException _failure(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) {
      return WorkOrderException(data['error'] as String);
    }
    return const WorkOrderException('Could not reach the server.');
  }

  WorkOrder _order(Map<String, dynamic> json) {
    List<Map<String, dynamic>> rows(String key) => [
      for (final row in (json[key] as List?) ?? const []) _map(row),
    ];
    List<MoneyRecord> money(String key) => [
      for (final row in rows(key))
        MoneyRecord(
          voucherNo: '${row['voucher_no']}',
          date: '${row['date']}',
          amount: _number(row['amount']),
          isCancelled: row['is_cancelled'] == true,
        ),
    ];
    final source = json['measurement_source'] as Map?;
    return WorkOrder(
      id: json['id'] as int,
      voucherNo: json['voucher_no'] as String,
      status: json['status'] as String,
      branchId: json['branch_id'] as int,
      customerContactId: json['customer_contact_id'] as int,
      customerLedgerId: json['customer_ledger_id'] as int,
      tailorContactId: json['tailor_contact_id'] as int,
      tailorLedgerId: json['tailor_ledger_id'] as int,
      customerPrice: _number(json['customer_price']),
      stitchingRate: _number(json['stitching_rate']),
      expectedDelivery: json['expected_delivery'] as String,
      finishedItemId: json['finished_item_id'] as int,
      customerAmountDue: _number(json['customer_amount_due']),
      tailorAmountDue: _number(json['tailor_amount_due']),
      measurements: [
        for (final row in rows('measurements'))
          OrderMeasurement(
            pointId: row['point_id'] as int,
            pointName: '${row['point_name'] ?? ''}'.trim(),
            length: _number(row['length']),
          ),
      ],
      materials: [
        for (final row in rows('raw_materials'))
          OrderMaterial(
            itemId: row['item_id'] as int,
            uomId: row['uom_id'] as int,
            quantity: _number(row['quantity']),
          ),
      ],
      advances: money('advances'),
      tailorPayments: money('tailor_payments'),
      source: source == null
          ? null
          : MeasurementSource(
              measuredOn: '${source['measured_on']}',
              notes: '${source['notes'] ?? ''}',
              style: Map<String, String>.from(source['style'] as Map),
              services: [
                for (final row in source['stitching'] as List) '${row['name']}',
              ],
            ),
    );
  }
}
