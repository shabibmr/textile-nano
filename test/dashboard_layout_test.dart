import 'package:algo_tailor/core/errors/failures.dart';
import 'package:algo_tailor/core/widgets/dashboard_tab_content.dart';
import 'package:algo_tailor/core/widgets/shell_links.dart';
import 'package:algo_tailor/features/contacts/domain/entities/contact.dart';
import 'package:algo_tailor/features/contacts/domain/repositories/contact_repository.dart';
import 'package:algo_tailor/features/inventory/domain/entities/item.dart';
import 'package:algo_tailor/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:algo_tailor/features/purchases/domain/entities/purchase_order.dart';
import 'package:algo_tailor/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_bloc.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_event.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_order.dart';
import 'package:algo_tailor/features/sales/domain/repositories/sales_repository.dart';
import 'package:algo_tailor/features/tailoring/domain/work_order.dart';
import 'package:algo_tailor/l10n/app_localizations.dart';
import 'package:dartz/dartz.dart' show Either, Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Width of the dashboard's own area, then card and link columns.
  const layouts = [
    (320.0, 1, 2),
    (390.0, 2, 2),
    (507.0, 2, 3),
    (675.0, 2, 3),
    (931.0, 4, 3),
    (1187.0, 4, 3),
    (1827.0, 4, 3),
  ];
  for (final (width, cards, links) in layouts) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('$width wide in $locale has $cards card columns and '
          '$links link columns', (tester) async {
        await _pump(tester, width: width, locale: locale);

        expect(tester.takeException(), isNull);
        expect(_columns(tester, _cardIcons), cards);
        expect(_columns(tester, _linkIcons), links);
      });
    }
  }

  testWidgets('text twice as large fits on a small phone', (tester) async {
    await _pump(tester, width: 320, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(_columns(tester, _cardIcons), 1);
    expect(_columns(tester, _linkIcons), 1);
  });

  testWidgets('link tiles stay about one line tall at any width', (
    tester,
  ) async {
    for (final width in [390.0, 1827.0]) {
      await _pump(tester, width: width);
      expect(
        tester.getSize(find.widgetWithText(InkWell, 'New Sale')).height,
        inInclusiveRange(64, 72),
      );
    }
  });
}

const _cardIcons = [
  Icons.payments_outlined,
  Icons.pending_actions,
  Icons.event_busy_outlined,
  Icons.inventory_2_outlined,
  Icons.people_outline,
];

const _linkIcons = [
  Icons.add_box_outlined,
  Icons.point_of_sale_outlined,
  Icons.shopping_cart_checkout_outlined,
  Icons.person_add_outlined,
  Icons.bar_chart_outlined,
  Icons.settings_outlined,
];

int _columns(WidgetTester tester, List<IconData> icons) => {
  for (final icon in icons) tester.getCenter(find.byIcon(icon)).dx.round(),
}.length;

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: BlocProvider(
          create: (_) =>
              DashboardBloc(
                _Sales(),
                _Contacts(),
                _Purchases(),
                _WorkOrders(),
                _Inventory(),
              )
                ..add(DashboardStarted()),
          child: ShellLinksScope(
            links: ShellLinks(),
            child: const DashboardTabContent(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Sales extends Fake implements SalesRepository {
  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() async =>
      const Right([]);
}

class _WorkOrders extends Fake implements WorkOrderRepository {
  @override
  Future<List<WorkOrder>> list() async => [];
}

class _Contacts extends Fake implements ContactRepository {
  @override
  Future<Either<Failure, List<Contact>>> getContacts() async => const Right([]);
}

class _Purchases extends Fake implements PurchaseRepository {
  @override
  Future<Either<Failure, List<PurchaseOrder>>> getPurchaseOrders() async =>
      const Right([]);
}

class _Inventory extends Fake implements InventoryRepository {
  @override
  Future<Either<Failure, List<Item>>> getItems() async => const Right([]);
}
