import 'package:algo_tailor/features/tailoring/domain/work_order.dart';
import 'package:algo_tailor/features/tailoring/presentation/work_order_detail_page.dart';
import 'package:algo_tailor/features/tailoring/presentation/work_order_form_page.dart';
import 'package:algo_tailor/features/tailoring/presentation/work_orders_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements WorkOrderRepository {
  List<WorkOrder> orders = [];
  String? failure;
  final created = <WorkOrderDraft>[];
  final updated = <WorkOrderDraft>[];
  final statuses = <String>[];
  final advances = <MoneyEntry>[];

  @override
  Future<List<WorkOrder>> list() async {
    if (failure != null) throw WorkOrderException(failure!);
    return orders;
  }

  @override
  Future<WorkOrder> get(int id) async => orders.firstWhere((o) => o.id == id);

  @override
  Future<WorkOrderLookups> lookups() async => const WorkOrderLookups(
    branches: [NamedOption(1, 'Main')],
    customers: [NamedOption(2, 'Asha')],
    tailors: [NamedOption(4, 'Ravi')],
    items: [NamedOption(6, 'Kandoora')],
    uoms: [NamedOption(9, 'Metre')],
    ledgers: [
      LedgerOption(3, 'Asha ledger', contactId: 2),
      LedgerOption(5, 'Ravi ledger', contactId: 4),
      LedgerOption(10, 'Cash', isCashOrBank: true),
    ],
  );

  @override
  Future<List<NamedOption>> measurementPoints(int itemId) async => const [
    NamedOption(7, 'Chest'),
    NamedOption(8, 'Thigh'),
  ];

  @override
  Future<SavedMeasurement?> latestMeasurement(int customerContactId) async =>
      const SavedMeasurement(id: 'revision-1', micrometres: {'chest': 1019175});

  @override
  Future<void> create(WorkOrderDraft draft) async {
    if (failure != null) throw WorkOrderException(failure!);
    created.add(draft);
  }

  @override
  Future<void> update(int id, WorkOrderDraft draft) async => updated.add(draft);

  @override
  Future<void> changeStatus(int id, String status) async =>
      statuses.add(status);

  @override
  Future<void> addAdvance(int id, MoneyEntry entry) async =>
      advances.add(entry);

  @override
  Future<void> addTailorPayment(int id, MoneyEntry entry) async {}
}

WorkOrder _order({
  int id = 11,
  String voucherNo = 'TWO-0011',
  String status = 'Draft',
  String expectedDelivery = '2099-01-10',
  double customerAmountDue = 150,
}) => WorkOrder(
  id: id,
  voucherNo: voucherNo,
  status: status,
  branchId: 1,
  customerContactId: 2,
  customerLedgerId: 3,
  tailorContactId: 4,
  tailorLedgerId: 5,
  customerPrice: 200,
  stitchingRate: 50,
  expectedDelivery: expectedDelivery,
  finishedItemId: 6,
  customerAmountDue: customerAmountDue,
  tailorAmountDue: 50,
  measurements: const [
    OrderMeasurement(pointId: 7, pointName: 'Chest', length: 40),
  ],
);

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label, String option) async {
  await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, String label) => tester
    .widget<TextField>(find.widgetWithText(TextField, label))
    .controller!
    .text;

Future<void> _save(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Save');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the list marks overdue orders and searches them', (
    tester,
  ) async {
    final repository = _Repository()
      ..orders = [
        _order(expectedDelivery: '2000-01-01'),
        _order(id: 12, voucherNo: 'TWO-0012', status: 'Delivered'),
      ];
    await _pump(tester, WorkOrdersPage(repository: repository));

    expect(find.text('2000-01-01 (overdue)'), findsOneWidget);
    expect(find.text('Asha'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), '0012');
    await tester.pump();
    expect(find.text('TWO-0011'), findsNothing);
    expect(find.text('TWO-0012'), findsOneWidget);
  });

  testWidgets('the list shows an empty state and a failure', (tester) async {
    final repository = _Repository();
    await _pump(tester, WorkOrdersPage(repository: repository));
    expect(find.text('No work orders to show.'), findsOneWidget);

    repository.failure = 'Please authenticate.';
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Please authenticate.'), findsOneWidget);
  });

  testWidgets('a new order fills saved lengths and sends what was entered', (
    tester,
  ) async {
    final repository = _Repository();
    await _pump(tester, WorkOrderFormPage(repository: repository));

    await _save(tester);
    expect(repository.created, isEmpty);
    expect(find.text('Required.'), findsWidgets);

    await _choose(tester, 'Customer', 'Asha');
    await _choose(tester, 'Tailor', 'Ravi');
    await _choose(tester, 'Finished item', 'Kandoora');
    // 1019175 micrometres is 40.125 inches; the server keeps two decimals.
    expect(_textOf(tester, 'Chest'), '40.13');
    expect(_textOf(tester, 'Thigh'), '');

    await tester.tap(find.widgetWithText(TextFormField, 'Expected delivery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Customer price'),
      '200',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Stitching rate'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Thigh'),
      '22 1/2',
    );
    await _save(tester);

    final draft = repository.created.single;
    expect(draft.branchId, 1);
    expect(draft.customerLedgerId, 3);
    expect(draft.tailorLedgerId, 5);
    expect(draft.measurements, {7: 40.13, 8: 22.5});
    expect(draft.customerMeasurementId, 'revision-1');
  });

  testWidgets('an edit locks what the server does not change', (tester) async {
    final repository = _Repository();
    await _pump(
      tester,
      WorkOrderFormPage(repository: repository, order: _order()),
    );

    for (final label in ['Branch', 'Finished item']) {
      final dropdown = tester.widget<DropdownButton<int>>(
        find.descendant(
          of: find.widgetWithText(DropdownButtonFormField<int>, label),
          matching: find.byType(DropdownButton<int>),
        ),
      );
      expect(dropdown.onChanged, isNull, reason: label);
    }
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Customer price'),
      '250',
    );
    await _save(tester);

    expect(repository.updated.single.customerPrice, 250);
    expect(repository.updated.single.measurements, {7: 40});
  });

  testWidgets('each status offers only its own actions', (tester) async {
    const actions = [
      'Start',
      'Complete',
      'Deliver',
      'Edit',
      'Add advance',
      'Pay tailor',
      'Cancel order',
    ];
    const money = ['Add advance', 'Pay tailor'];
    final expected = {
      'Draft': ['Start', 'Edit', ...money, 'Cancel order'],
      'Started': ['Complete', 'Edit', ...money, 'Cancel order'],
      'Completed': ['Deliver', 'Edit', ...money, 'Cancel order'],
      'Delivered': money,
      'Cancelled': <String>[],
    };
    for (final MapEntry(key: status, value: shown) in expected.entries) {
      final repository = _Repository()..orders = [_order(status: status)];
      await _pump(
        tester,
        WorkOrderDetailPage(
          key: ValueKey(status),
          repository: repository,
          orderId: 11,
        ),
      );
      for (final action in actions) {
        expect(
          find.text(action),
          shown.contains(action) ? findsOneWidget : findsNothing,
          reason: '$status: $action',
        );
      }
    }
  });

  testWidgets('cancelling asks first and an advance is recorded', (
    tester,
  ) async {
    final repository = _Repository()..orders = [_order(customerAmountDue: -20)];
    await _pump(
      tester,
      WorkOrderDetailPage(repository: repository, orderId: 11),
    );
    expect(find.text('20.00 credit to the customer'), findsOneWidget);

    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    expect(find.textContaining('TWO-0011-S'), findsOneWidget);
    await tester.tap(find.text('Keep order'));
    await tester.pumpAndSettle();
    expect(repository.statuses, isEmpty);

    await tester.tap(find.text('Add advance'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '75');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Voucher number'),
      'R-1',
    );
    await _save(tester);

    final entry = repository.advances.single;
    expect(entry.amount, 75);
    expect(entry.voucherNo, 'R-1');
    expect(entry.cashLedgerId, 10);
  });
}
