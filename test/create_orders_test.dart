import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/features/contacts/domain/entities/contact.dart';
import 'package:algo_tailor/features/purchases/data/repositories/api_purchase_repository.dart';
import 'package:algo_tailor/features/purchases/domain/entities/purchase_order.dart';
import 'package:algo_tailor/features/sales/data/repositories/api_sales_repository.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_order.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a new sales order goes to the first branch with its customer',
    () async {
      final server = _Server();
      final result = await ApiSalesRepository(_dio(server)).createSalesOrder(
        SalesOrder(
          id: 'draft',
          orderNumber: 'SO-1',
          customer: const Contact(
            id: '12',
            name: 'Asha',
            type: ContactType.customer,
          ),
          orderDate: DateTime(2026, 12, 28),
          items: const [],
        ),
      );

      expect(result.isRight(), isTrue, reason: '$result');
      expect(server.posted, containsPair('branchId', 7));
      expect(server.posted, containsPair('contactId', 12));
    },
  );

  test(
    'a new purchase order goes to the first branch with its supplier',
    () async {
      final server = _Server();
      final result = await ApiPurchaseRepository(_dio(server))
          .createPurchaseOrder(
            PurchaseOrder(
              id: 'draft',
              poNumber: 'PO-1',
              supplier: const Contact(
                id: '34',
                name: 'Ravi',
                type: ContactType.supplier,
              ),
              orderDate: DateTime(2026, 12, 28),
              items: const [],
            ),
          );

      expect(result.isRight(), isTrue, reason: '$result');
      expect(server.posted, containsPair('branchId', 7));
      expect(server.posted, containsPair('contactId', 34));
    },
  );

  test('saved purchase orders keep their totals, from every page', () async {
    final result = await ApiPurchaseRepository(
      _dio(_Server()),
    ).getPurchaseOrders();

    final orders = result.getOrElse(() => []);
    expect(orders.map((order) => order.totalAmount), [250.5, 99]);
  });
}

Dio _dio(_Server server) =>
    Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
      ..httpClientAdapter = server;

class _Server implements HttpClientAdapter {
  Map<String, dynamic>? posted;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object body;
    if (options.method == 'POST') {
      posted = Map<String, dynamic>.from(options.data as Map);
      body = {'id': 1, ...posted!};
    } else if (options.path == '/branches') {
      body = [
        {'branchId': 7, 'branchName': 'Main'},
      ];
    } else {
      final page = options.queryParameters['page'] as int;
      body = {
        'data': [
          {'id': page, 'totalAmount': page == 1 ? '250.50' : '99.00'},
        ],
        'totalPages': 2,
      };
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
