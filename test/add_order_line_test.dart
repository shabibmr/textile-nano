import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/core/widgets/shell_links.dart';
import 'package:algo_tailor/features/contacts/data/repositories/api_contacts_repository.dart';
import 'package:algo_tailor/features/contacts/domain/repositories/contact_repository.dart';
import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:algo_tailor/features/purchases/data/repositories/api_purchase_repository.dart';
import 'package:algo_tailor/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:algo_tailor/features/purchases/presentation/pages/purchases_page.dart';
import 'package:algo_tailor/features/sales/data/repositories/api_sales_repository.dart';
import 'package:algo_tailor/features/sales/domain/repositories/sales_repository.dart';
import 'package:algo_tailor/features/sales/presentation/pages/sales_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a product can be added to a sales order', (tester) async {
    await _pump(tester, const SalesPage());
    await _open(tester, 'New Order', 'Add Product');

    expect(find.widgetWithText(AlertDialog, 'Unit Price'), findsOneWidget);
  });

  testWidgets('a product can be added to a purchase order', (tester) async {
    await _pump(tester, const PurchasesPage());
    await _open(tester, 'New Purchase', 'Add Product');

    expect(find.widgetWithText(AlertDialog, 'Unit Cost'), findsOneWidget);
  });

  testWidgets('an item can be added to a sales invoice', (tester) async {
    await _pump(tester, const SalesPage());
    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle();
    await _open(tester, 'New Invoice', 'Add Item');

    expect(find.byType(AlertDialog), findsOneWidget);
  });
}

/// The pages get their repositories from above the app, as in `main.dart`.
Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
    ..httpClientAdapter = _EmptyShop();
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SalesRepository>.value(
          value: ApiSalesRepository(dio),
        ),
        RepositoryProvider<PurchaseRepository>.value(
          value: ApiPurchaseRepository(dio),
        ),
        RepositoryProvider<ContactRepository>.value(
          value: ApiContactsRepository(dio),
        ),
        RepositoryProvider<InventoryRepository>.value(
          value: ApiInventoryRepository(dio),
        ),
      ],
      child: MaterialApp(
        home: ShellLinksScope(
          links: ShellLinks(),
          child: Scaffold(body: page),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String form, String addButton) async {
  await tester.tap(find.text(form));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(addButton));
  await tester.tap(find.text(addButton));
  await tester.pumpAndSettle();
}

class _EmptyShop implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final paged = options.queryParameters.containsKey('page');
    return ResponseBody.fromString(
      jsonEncode(paged ? {'data': [], 'totalPages': 1} : []),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
