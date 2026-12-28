import 'package:algo_tailor/core/widgets/shell_links.dart';
import 'package:algo_tailor/features/purchases/data/repositories/mock_purchase_repository.dart';
import 'package:algo_tailor/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:algo_tailor/features/purchases/presentation/pages/purchases_page.dart';
import 'package:algo_tailor/features/sales/data/repositories/mock_sales_repository.dart';
import 'package:algo_tailor/features/sales/domain/repositories/sales_repository.dart';
import 'package:algo_tailor/features/sales/presentation/pages/sales_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sales orders and invoices show amounts in AED', (tester) async {
    await _pump(
      tester,
      RepositoryProvider<SalesRepository>(
        create: (_) => MockSalesRepository(),
        child: const SalesPage(),
      ),
    );
    expect(find.textContaining('AED '), findsWidgets);
    expect(find.textContaining(r'$'), findsNothing);

    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('AED 1,000.00'), findsWidgets);
    expect(find.textContaining(r'$'), findsNothing);
  });

  testWidgets('purchase orders show amounts in AED', (tester) async {
    await _pump(
      tester,
      RepositoryProvider<PurchaseRepository>(
        create: (_) => MockPurchaseRepository(),
        child: const PurchasesPage(),
      ),
    );
    expect(find.textContaining('AED '), findsWidgets);
    expect(find.textContaining(r'$'), findsNothing);
  });
}

Future<void> _pump(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ShellLinksScope(links: ShellLinks(), child: page),
      ),
    ),
  );
  await tester.pumpAndSettle(const Duration(seconds: 1));
}
