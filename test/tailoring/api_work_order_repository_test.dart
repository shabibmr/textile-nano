import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/features/tailoring/data/api_work_order_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/work_order.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers each path with a canned body and remembers what was sent.
class _Server implements HttpClientAdapter {
  _Server(this.answers);

  final Map<String, (int, Object)> answers;
  final sent = <String, Object?>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key = '${options.method} ${options.path}';
    sent[key] = options.data;
    final (status, body) = answers[key] ?? (404, {'error': 'No $key'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiWorkOrderRepository _repository(_Server server) => ApiWorkOrderRepository(
  Dio(BaseOptions(baseUrl: 'http://shop.test/api'))..httpClientAdapter = server,
);

const _path = '/transactions/tailor-work-orders';

const _draft = WorkOrderDraft(
  branchId: 1,
  customerContactId: 2,
  customerLedgerId: 3,
  tailorContactId: 4,
  tailorLedgerId: 5,
  customerPrice: 200,
  stitchingRate: 50,
  expectedDelivery: '2027-01-10',
  finishedItemId: 6,
  measurements: {7: 40.5},
  materials: [OrderMaterial(itemId: 8, uomId: 9, quantity: 2.5)],
  customerMeasurementId: 'revision-1',
);

void main() {
  test('an order is read with its money history and saved record', () async {
    final server = _Server({
      'GET $_path/11': (
        200,
        {
          'id': 11,
          'voucher_no': 'TWO-0011',
          'status': 'Started',
          'branch_id': 1,
          'customer_contact_id': 2,
          'customer_ledger_id': 3,
          'tailor_contact_id': 4,
          'tailor_ledger_id': 5,
          'customer_price': 200,
          'stitching_rate': 50,
          'expected_delivery': '2027-01-10',
          'finished_item_id': 6,
          'customer_amount_due': 150,
          'tailor_amount_due': 50,
          'measurements': [
            {'point_id': 7, 'point_name': ' chest ', 'length': 40.5},
          ],
          'raw_materials': [
            {'item_id': 8, 'uom_id': 9, 'quantity': 2.5},
          ],
          'advances': [
            {
              'voucher_no': 'R-1',
              'date': '2026-12-28',
              'amount': 50,
              'is_cancelled': false,
            },
          ],
          'tailor_payments': <Object>[],
          'measurement_source': {
            'id': 'revision-1',
            'measured_on': '2026-12-27T10:00:00.000Z',
            'notes': 'loose fit',
            'style': {'neck': 'stand_collar'},
            'stitching': [
              {'id': 'basic', 'name': 'Basic stitching', 'base_price': 5000},
            ],
          },
        },
      ),
    });

    final order = await _repository(server).get(11);

    expect(order.voucherNo, 'TWO-0011');
    expect(order.nextStatus, 'Completed');
    expect(order.measurements.single.pointName, 'chest');
    expect(order.materials.single.quantity, 2.5);
    expect(order.advances.single.amount, 50);
    expect(order.source!.services, ['Basic stitching']);
  });

  test('lookups read both key styles and split the parties', () async {
    final server = _Server({
      'GET /branches': (
        200,
        [
          {'branchId': 1, 'branchName': 'Main'},
        ],
      ),
      'GET /contacts': (
        200,
        [
          {'contact_id': 2, 'contact_name': 'Asha', 'contact_type': 'Customer'},
          {'contact_id': 4, 'contact_name': 'Ravi', 'contact_type': 'Vendor'},
          {'contact_id': 5, 'contact_name': 'Both', 'contact_type': 'Both'},
        ],
      ),
      'GET /items': (
        200,
        [
          {'item_id': 6, 'item_name': 'Kandoora'},
        ],
      ),
      'GET /uoms': (
        200,
        [
          {'uomId': 9, 'uomName': 'Metre'},
        ],
      ),
      'GET /ledgers': (
        200,
        [
          {'ledger_id': 3, 'ledger_name': 'Asha', 'contact_id': 2},
          {'ledger_id': 10, 'ledger_name': 'Cash', 'is_cash_account': 1},
        ],
      ),
    });

    final lookups = await _repository(server).lookups();

    expect(lookups.branches.single.name, 'Main');
    expect(lookups.customers.map((c) => c.id), [2, 5]);
    expect(lookups.tailors.map((c) => c.id), [4, 5]);
    expect(lookups.uoms.single.id, 9);
    expect(lookups.ledgersOf(2).single.id, 3);
    expect(lookups.cashAndBank.single.name, 'Cash');
  });

  test('create sends every field and edit only what can change', () async {
    final server = _Server({
      'POST $_path': (201, {'id': 11}),
      'PUT $_path/11': (200, {'id': 11}),
    });

    await _repository(server).create(_draft);
    await _repository(server).update(11, _draft);

    final created = server.sent['POST $_path']! as Map;
    expect(created['branch_id'], 1);
    expect(created['customer_measurement_id'], 'revision-1');
    expect(created['measurements'], [
      {'point_id': 7, 'length': 40.5},
    ]);
    expect(created.containsKey('quantity'), isFalse);
    final edited = server.sent['PUT $_path/11']! as Map;
    expect(edited['customer_price'], 200);
    for (final locked in [
      'branch_id',
      'finished_item_id',
      'expected_delivery',
      'customer_measurement_id',
    ]) {
      expect(edited.containsKey(locked), isFalse, reason: locked);
    }
  });

  test('a refusal carries the message from the server', () async {
    final server = _Server({
      'POST $_path': (400, {'error': 'No active fiscal year.'}),
    });

    await expectLater(
      _repository(server).create(_draft),
      throwsA(
        isA<WorkOrderException>().having(
          (e) => e.message,
          'message',
          'No active fiscal year.',
        ),
      ),
    );
    await expectLater(
      _repository(server).lookups(),
      throwsA(isA<WorkOrderException>()),
    );
  });
}
