import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/features/contacts/domain/entities/contact.dart';
import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/inventory/domain/entities/product.dart';
import 'package:algo_tailor/features/purchases/data/repositories/api_purchase_repository.dart';
import 'package:algo_tailor/features/purchases/domain/entities/purchase_order.dart';
import 'package:algo_tailor/features/sales/data/repositories/api_sales_repository.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_invoice.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_order.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _metre = Uom(id: 3, name: 'Metre', symbol: 'm');
const _cloth = Product(id: 5, name: 'Cloth', defaultUom: _metre);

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
          items: const [
            SalesOrderItem(
              id: 'a',
              product: _cloth,
              quantity: 2,
              unitPrice: 100,
            ),
          ],
        ),
      );

      expect(result.isRight(), isTrue, reason: '$result');
      expect(server.posted, containsPair('branchId', 7));
      expect(server.posted, containsPair('contactId', 12));
      expect(server.posted, containsPair('fiscalYear', '2031-32'));
      expect(server.line, containsPair('itemId', 5));
      expect(server.line, containsPair('uomId', 3));
      expect(server.line, containsPair('netAmount', 200));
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
              items: const [
                PurchaseOrderItem(
                  id: 'a',
                  product: _cloth,
                  quantity: 3,
                  unitCost: 50,
                ),
              ],
            ),
          );

      expect(result.isRight(), isTrue, reason: '$result');
      expect(server.posted, containsPair('branchId', 7));
      expect(server.posted, containsPair('contactId', 34));
      expect(server.posted, containsPair('fiscalYear', '2031-32'));
      expect(server.line, containsPair('itemId', 5));
      expect(server.line, containsPair('uomId', 3));
      expect(server.line, containsPair('netAmount', 150));
    },
  );

  test('saved purchase orders keep their totals, from every page', () async {
    final result = await ApiPurchaseRepository(
      _dio(_Server()),
    ).getPurchaseOrders();

    final orders = result.getOrElse(() => []);
    expect(orders.map((order) => order.totalAmount), [250.5, 99]);
  });

  test('a new sales invoice keeps its customer and items', () async {
    final server = _Server();
    final result = await ApiSalesRepository(_dio(server)).createSalesInvoice(
      SalesInvoice(
        id: 'draft',
        voucherNo: 'INV-1',
        voucherDate: DateTime(2026, 12, 28),
        customer: const Contact(
          id: '12',
          name: 'Asha',
          type: ContactType.customer,
        ),
        items: const [
          SalesInvoiceItem(
            id: 'a',
            item: _cloth,
            quantity: 2,
            rate: 100,
            grossAmount: 200,
            taxPercent: 5,
            taxAmount: 10,
            netAmount: 210,
            godown: Godown(id: 9, godownName: 'Shop'),
            uom: _metre,
          ),
        ],
        totalAmount: 210,
        subTotal: 200,
        taxTotal: 10,
        branchId: 1,
        fiscalYear: '',
        createdOn: DateTime(2026, 12, 28),
        createdBy: 1,
      ),
    );

    expect(result.isRight(), isTrue, reason: '$result');
    expect(server.posted, containsPair('branchId', 7));
    expect(server.posted, containsPair('contactId', 12));
    expect(server.posted, containsPair('fiscalYear', '2031-32'));
    expect(server.posted, containsPair('taxTotal', 10));
    expect(server.line, containsPair('itemId', 5));
    expect(server.line, containsPair('uomId', 3));
    expect(server.line, containsPair('godownId', 9));
    expect(server.line, containsPair('netAmount', 210));
  });

  test('nothing is posted without an active fiscal year', () async {
    final server = _Server(activeYear: null);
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

    expect(
      result.fold((failure) => failure.message, (_) => ''),
      contains('active fiscal year'),
    );
    expect(server.posted, isNull);
  });

  test('an item is saved and read with its unit', () async {
    final server = _Server();
    final repository = ApiInventoryRepository(_dio(server));

    await repository.createItem(_cloth);
    expect(server.posted, containsPair('default_uom_id', 3));

    final units = (await repository.getUoms()).getOrElse(() => []);
    final items = (await repository.getItems()).getOrElse(() => []);
    expect(units, [_metre]);
    // The item form picks the unit from the list by equality.
    expect(items.single.defaultUom, units.single);
  });
}

Dio _dio(_Server server) =>
    Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
      ..httpClientAdapter = server;

const _unit = {
  'uomId': 3,
  'uomName': 'Metre',
  'uomSymbol': 'm',
  'decimalPoints': 2,
};

class _Server implements HttpClientAdapter {
  _Server({this.activeYear = '2031-32'});

  final String? activeYear;
  Map<String, dynamic>? posted;

  Map<String, dynamic> get line =>
      Map<String, dynamic>.from((posted!['lineItems'] as List).single as Map);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object body;
    var status = 200;
    if (options.method == 'POST') {
      posted = Map<String, dynamic>.from(options.data as Map);
      body = {'id': 1, ...posted!};
    } else if (options.path == '/fiscal-years/active') {
      status = activeYear == null ? 404 : 200;
      body = {'yearName': activeYear};
    } else if (options.path == '/branches') {
      body = [
        {'branchId': 7, 'branchName': 'Main'},
      ];
    } else if (options.path == '/uoms') {
      body = [_unit];
    } else if (options.path == '/items') {
      body = [
        {'item_id': 5, 'item_name': 'Cloth', 'defaultUom': _unit},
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
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
