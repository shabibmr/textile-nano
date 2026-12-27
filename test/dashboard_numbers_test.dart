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

  for (final path in ['/transactions/sales-orders', '/contacts']) {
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

DashboardBloc _bloc(_Server server) {
  final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
    ..httpClientAdapter = server;
  return DashboardBloc(
    ApiSalesRepository(dio),
    ApiInventoryRepository(dio),
    ApiContactsRepository(dio),
    ApiPurchaseRepository(dio),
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
