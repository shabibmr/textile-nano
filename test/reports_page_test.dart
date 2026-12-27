import 'package:algo_tailor/features/reports/presentation/pages/reports_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('lists the twelve shop reports', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ReportsPage())),
    );

    expect(reportDefinitions.map((report) => report.path).toList(), const [
      '/reports/tailor-work-orders',
      '/reports/delivery-due',
      '/reports/customer-amount-due',
      '/reports/tailor-amount-due',
      '/reports/finished-item-sales',
      '/reports/raw-material-issued',
      '/reports/stock',
      '/reports/ledger-statement',
      '/reports/cash-book',
      '/reports/bank-book',
      '/reports/day-book',
      '/reports/bill-wise-outstanding',
    ]);

    for (final title in _titles) {
      await _scrollTo(tester, title);
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('each report opens its viewer and returns to the list', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ReportsPage())),
    );

    const filters = {
      'Tailor work order register': 'range',
      'Delivery due': 'as_of',
      'Customer amount due': 'none',
      'Tailor amount due': 'none',
      'Finished-item sales': 'range',
      'Raw material issued': 'range',
      'Stock': 'as_of',
      'Ledger statement': 'ledger',
      'Cash book': 'range',
      'Bank book': 'range',
      'Day book': 'range',
      'Bill-wise outstanding': 'none',
    };

    for (final entry in filters.entries) {
      await _scrollTo(tester, entry.key);
      await tester.tap(find.text(entry.key));
      await tester.pump();

      expect(find.text(entry.key), findsOneWidget);
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Excel'), findsOneWidget);
      expect(find.text('PDF'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Excel'))
            .onPressed,
        isNull,
      );
      expect(
        find.text(
          entry.value == 'none'
              ? 'Run the report.'
              : 'Set the filters, then run the report.',
        ),
        findsOneWidget,
      );
      _expectFilter(entry.value);

      await tester.tap(find.byTooltip('All reports'));
      await tester.pump();
      expect(find.text('Run'), findsNothing);
      await _scrollTo(tester, entry.key);
      expect(find.text(entry.key), findsOneWidget);
    }
  });

  testWidgets('wide layout keeps the report list beside the open report', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ReportsPage())),
    );

    await tester.scrollUntilVisible(
      find.text('Cash book'),
      400,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(find.text('Cash book'));
    await tester.pump();

    expect(find.text('Day book'), findsOneWidget);
    expect(find.text('Cash book'), findsWidgets);
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('From'), findsOneWidget);
    expect(find.byTooltip('All reports'), findsNothing);
  });
}

const _titles = [
  'Tailor work order register',
  'Delivery due',
  'Customer amount due',
  'Tailor amount due',
  'Finished-item sales',
  'Raw material issued',
  'Stock',
  'Ledger statement',
  'Cash book',
  'Bank book',
  'Day book',
  'Bill-wise outstanding',
];

Future<void> _scrollTo(WidgetTester tester, String title) {
  return tester.scrollUntilVisible(
    find.text(title),
    400,
    scrollable: find.byType(Scrollable),
  );
}

void _expectFilter(String filter) {
  switch (filter) {
    case 'range':
      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
      expect(find.text('Ledger'), findsNothing);
    case 'as_of':
      expect(find.text('As of (YYYY-MM-DD)'), findsOneWidget);
      expect(find.text('From'), findsNothing);
    case 'ledger':
      expect(find.text('Ledger'), findsOneWidget);
      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
    case 'none':
      expect(find.text('From'), findsNothing);
      expect(find.text('As of (YYYY-MM-DD)'), findsNothing);
      expect(find.text('Ledger'), findsNothing);
  }
}
