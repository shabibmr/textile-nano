import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/core/widgets/dashboard_tab_content.dart';
import 'package:algo_tailor/core/widgets/shell_links.dart';
import 'package:algo_tailor/features/contacts/data/repositories/api_contacts_repository.dart';
import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/purchases/data/repositories/api_purchase_repository.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_bloc.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_event.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_state.dart';
import 'package:algo_tailor/features/sales/data/repositories/api_sales_repository.dart';
import 'package:algo_tailor/features/tailoring/data/api_work_order_repository.dart';
import 'package:algo_tailor/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('totals every page of orders and leaves out cancelled ones', () async {
    final stats = await _load(
      _Server()
        ..orderPages = [
          [_order(1, '1000.50', 'Approved'), _order(2, '99.00', 'Cancelled')],
          [_order(3, '200.00', 'Draft')],
        ],
    );

    expect(stats.totalSales, 1200.5);
    expect(stats.pendingOrders, 1);
    expect(stats.totalCustomers, 1);
  });

  test('a refresh picks up new orders without a loading state', () async {
    final server = _Server();
    final bloc = _bloc(server)..add(DashboardStarted());
    await bloc.stream.firstWhere((state) => state is DashboardLoadSuccess);

    server.orderPages = [
      [_order(1, '75.00', 'Draft')],
    ];
    bloc.add(DashboardRefreshRequested());

    final next = await bloc.stream.first;
    expect((next as DashboardLoadSuccess).stats.totalSales, 75);
  });

  test('counts only open work orders past their delivery date', () async {
    final stats = await _load(
      _Server()
        ..workOrders = [
          _workOrder(1, 'Started', '2020-01-01'),
          _workOrder(2, 'Started', '2999-01-01'),
          _workOrder(3, 'Delivered', '2020-01-01'),
          _workOrder(4, 'Cancelled', '2020-01-01'),
        ],
    );

    expect(stats.overdueWorkOrders, 1);
  });

  test('counts items whose stock is at or below the reorder level', () async {
    final stats = await _load(
      _Server()
        ..items = [
          {
            'item_id': 1,
            'item_name': 'Silk',
            'reorder_level': '5',
            'quantity_on_hand': '2',
          },
          {
            'item_id': 2,
            'item_name': 'Cotton',
            'reorder_level': '1',
            'quantity_on_hand': '4',
          },
          {'item_id': 3, 'item_name': 'Buttons', 'quantity_on_hand': '0'},
        ],
    );

    expect(stats.lowStockItems, 1);
  });

  for (final path in [
    '/transactions/sales-orders',
    '/contacts',
    '/transactions/tailor-work-orders',
  ]) {
    testWidgets('a failure of $path shows Retry, which loads the numbers', (
      tester,
    ) async {
      final server = _Server()
        ..orderPages = [
          [_order(1, '1284350.5', 'Draft')],
        ]
        ..failing = path;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider(
              create: (_) => _bloc(server)..add(DashboardStarted()),
              child: ShellLinksScope(
                links: ShellLinks(),
                child: const DashboardTabContent(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('The dashboard numbers could not be loaded.'),
        findsOneWidget,
      );
      expect(find.text('Total Sales'), findsNothing);

      server.failing = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('AED 1,284,350.50'), findsOneWidget);
    });
  }
}

Map<String, Object?> _order(int id, String total, String status) => {
  'id': id,
  'voucherNo': 'SO-$id',
  'voucherDate': '2026-12-01',
  'totalAmount': total,
  'status': status,
};

Map<String, Object?> _workOrder(int id, String status, String delivery) => {
  'id': id,
  'voucher_no': 'WO-$id',
  'status': status,
  'branch_id': 1,
  'customer_contact_id': 1,
  'customer_ledger_id': 1,
  'tailor_contact_id': 2,
  'tailor_ledger_id': 2,
  'customer_price': '200.00',
  'stitching_rate': '50.00',
  'expected_delivery': delivery,
  'finished_item_id': 1,
  'customer_amount_due': '200.00',
  'tailor_amount_due': '50.00',
  'measurements': <Object>[],
  'raw_materials': <Object>[],
  'advances': <Object>[],
  'tailor_payments': <Object>[],
};

DashboardBloc _bloc(_Server server) {
  final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
    ..httpClientAdapter = server;
  return DashboardBloc(
    ApiSalesRepository(dio),
    ApiContactsRepository(dio),
    ApiPurchaseRepository(dio),
    ApiWorkOrderRepository(dio),
    ApiInventoryRepository(dio),
  );
}

Future<DashboardStats> _load(_Server server) async {
  final bloc = _bloc(server)..add(DashboardStarted());
  final state = await bloc.stream.firstWhere(
    (state) => state is! DashboardLoadInProgress,
  );
  return (state as DashboardLoadSuccess).stats;
}

class _Server implements HttpClientAdapter {
  List<List<Map<String, Object?>>> orderPages = [[]];
  List<Map<String, Object?>> workOrders = [];
  List<Map<String, Object?>> items = [];

  /// The path that answers with an error.
  String? failing;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = switch (options.path) {
      '/transactions/sales-orders' => {
        'data': orderPages[(options.queryParameters['page'] as int) - 1],
        'totalPages': orderPages.length,
      },
      '/transactions/tailor-work-orders' => workOrders,
      '/items' => items,
      '/contacts' => [
        {'contact_id': 1, 'contact_name': 'Asha', 'contact_type': 'Customer'},
        {'contact_id': 2, 'contact_name': 'Ravi', 'contact_type': 'Vendor'},
      ],
      _ => <Object>[],
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      options.path == failing ? 500 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
