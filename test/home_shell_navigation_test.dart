import 'dart:convert';
import 'dart:typed_data';

import 'package:algo_tailor/core/services/tenant_provider.dart';
import 'package:algo_tailor/core/widgets/home_shell.dart';
import 'package:algo_tailor/features/accounts/data/repositories/api_account_repository.dart';
import 'package:algo_tailor/features/accounts/domain/repositories/account_repository.dart';
import 'package:algo_tailor/features/contacts/data/repositories/api_contacts_repository.dart';
import 'package:algo_tailor/features/contacts/domain/repositories/contact_repository.dart';
import 'package:algo_tailor/features/hr/data/datasources/department_remote_data_source.dart';
import 'package:algo_tailor/features/hr/data/datasources/designation_remote_data_source.dart';
import 'package:algo_tailor/features/hr/data/repositories/department_repository_impl.dart';
import 'package:algo_tailor/features/hr/data/repositories/designation_repository_impl.dart';
import 'package:algo_tailor/features/hr/domain/repositories/department_repository.dart';
import 'package:algo_tailor/features/hr/domain/repositories/designation_repository.dart';
import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:algo_tailor/features/purchases/data/repositories/api_purchase_repository.dart';
import 'package:algo_tailor/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_bloc.dart';
import 'package:algo_tailor/features/sales/data/repositories/api_sales_repository.dart';
import 'package:algo_tailor/features/sales/domain/repositories/sales_repository.dart';
import 'package:algo_tailor/features/settings/presentation/bloc/language_cubit.dart';
import 'package:algo_tailor/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:algo_tailor/features/users/data/datasources/user_group_remote_data_source.dart';
import 'package:algo_tailor/features/users/data/repositories/user_group_repository_impl.dart';
import 'package:algo_tailor/features/users/domain/repositories/user_group_repository.dart';
import 'package:algo_tailor/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tabs = [
  'Dashboard',
  'Reports',
  'Inventory',
  'Contacts',
  'Work orders',
  'Accounts',
  'Sales',
  'Purchases',
  'Groups',
  'Departments',
  'Designations',
];

void main() {
  // The default test font is far wider than the app's, and overflows headers.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final font = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
    await font.load();
  });

  testWidgets('a phone reaches every tab through More', (tester) async {
    await _pump(tester, const Size(390, 844));

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    for (var index = 0; index < _tabs.length; index++) {
      await tester.tap(find.widgetWithText(NavigationDestination, 'More'));
      await _settle(tester);
      final entry = find.widgetWithText(
        NavigationDrawerDestination,
        _tabs[index],
      );
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await _settle(tester);
      expect(_openTab(tester), index);
      expect(find.byType(NavigationDrawer), findsNothing);
    }
    // Designations is not in the bar, so More is marked instead.
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
    await _close(tester);
  });

  testWidgets('the phone bar opens its own tabs', (tester) async {
    await _pump(tester, const Size(390, 844));

    for (final label in ['Work orders', 'Sales', 'Contacts', 'Dashboard']) {
      await tester.tap(find.widgetWithText(NavigationDestination, label));
      await _settle(tester);
      expect(_openTab(tester), _tabs.indexOf(label));
    }
    await _close(tester);
  });

  for (final size in const [Size(768, 1024), Size(1366, 600)]) {
    testWidgets('the side menu reaches every tab at $size', (tester) async {
      await _pump(tester, size);

      expect(find.byType(NavigationBar), findsNothing);
      for (var index = 0; index < _tabs.length; index++) {
        final entry = find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text(_tabs[index]),
        );
        await tester.ensureVisible(entry);
        await tester.tap(entry);
        await _settle(tester);
        expect(_openTab(tester), index);
      }
      await _close(tester);
    });
  }

  testWidgets('the open tab survives a resize', (tester) async {
    await _pump(tester, const Size(1366, 768));
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Accounts'),
      ),
    );
    await _settle(tester);

    tester.view.physicalSize = const Size(390, 844);
    await _settle(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(_openTab(tester), _tabs.indexOf('Accounts'));
    await _close(tester);
  });
}

int? _openTab(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack).first).index;

/// Closes the shell. In debug builds ShellActionRegistration throws here, as it
/// looks up the shell from a page that is already gone. Not what is tested.
Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox());
  tester.takeException();
}

/// Loading spinners never settle, so step past the animations instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final dio = Dio(BaseOptions(baseUrl: 'http://shop.test/api'))
    ..httpClientAdapter = _EmptyServer();
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Dio>.value(value: dio),
        RepositoryProvider<TenantProvider>(create: (_) => TenantProvider()),
        RepositoryProvider<SalesRepository>(
          create: (_) => ApiSalesRepository(dio),
        ),
        RepositoryProvider<InventoryRepository>(
          create: (_) => ApiInventoryRepository(dio),
        ),
        RepositoryProvider<ContactRepository>(
          create: (_) => ApiContactsRepository(dio),
        ),
        RepositoryProvider<AccountRepository>(
          create: (_) => ApiAccountRepository(dio),
        ),
        RepositoryProvider<PurchaseRepository>(
          create: (_) => ApiPurchaseRepository(dio),
        ),
        RepositoryProvider<UserGroupRepository>(
          create: (_) => UserGroupRepositoryImpl(
            remoteDataSource: UserGroupRemoteDataSourceImpl(client: dio),
          ),
        ),
        RepositoryProvider<DepartmentRepository>(
          create: (_) => DepartmentRepositoryImpl(
            remoteDataSource: DepartmentRemoteDataSourceImpl(client: dio),
          ),
        ),
        RepositoryProvider<DesignationRepository>(
          create: (_) => DesignationRepositoryImpl(
            remoteDataSource: DesignationRemoteDataSourceImpl(client: dio),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LanguageCubit(prefs)),
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(
            create: (context) => DashboardBloc(
              context.read<SalesRepository>(),
              context.read<InventoryRepository>(),
              context.read<ContactRepository>(),
              context.read<PurchaseRepository>(),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShell(),
        ),
      ),
    ),
  );
  await _settle(tester);
}

/// Has no records of any kind.
class _EmptyServer implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(const <Object>[]),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
