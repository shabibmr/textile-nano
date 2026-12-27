import 'package:algo_tailor/core/errors/failures.dart';
import 'package:algo_tailor/core/widgets/dashboard_tab_content.dart';
import 'package:algo_tailor/core/widgets/shell_links.dart';
import 'package:algo_tailor/features/contacts/domain/entities/contact.dart';
import 'package:algo_tailor/features/contacts/domain/repositories/contact_repository.dart';
import 'package:algo_tailor/features/inventory/domain/entities/brand.dart';
import 'package:algo_tailor/features/inventory/domain/entities/godown.dart';
import 'package:algo_tailor/features/inventory/domain/entities/inventory_group.dart';
import 'package:algo_tailor/features/inventory/domain/entities/item.dart';
import 'package:algo_tailor/features/inventory/domain/entities/item_category.dart';
import 'package:algo_tailor/features/inventory/domain/entities/tax_master.dart';
import 'package:algo_tailor/features/inventory/domain/entities/uom.dart';
import 'package:algo_tailor/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:algo_tailor/features/purchases/domain/entities/purchase_order.dart';
import 'package:algo_tailor/features/purchases/domain/repositories/purchase_repository.dart';
import 'package:algo_tailor/features/reports/presentation/bloc/dashboard_bloc.dart';
import 'package:algo_tailor/features/sales/domain/entities/credit_note.dart';
import 'package:algo_tailor/features/sales/domain/entities/delivery_note.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_invoice.dart';
import 'package:algo_tailor/features/sales/domain/entities/sales_order.dart';
import 'package:algo_tailor/features/sales/domain/repositories/sales_repository.dart';
import 'package:algo_tailor/l10n/app_localizations.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('quick links open the matching tab action or email settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final links = ShellLinks();
    final opened = <String>[];
    int? tab;
    links.selectTab = (index) => tab = index;
    links.addProduct = () => opened.add('product');
    links.newSale = () => opened.add('sale');
    links.newPurchase = () => opened.add('purchase');
    links.addContact = () => opened.add('contact');

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider(
            create: (_) => DashboardBloc(
              _UnusedSales(),
              _UnusedInventory(),
              _UnusedContacts(),
              _UnusedPurchases(),
            ),
            child: ShellLinksScope(
              links: links,
              child: const DashboardTabContent(),
            ),
          ),
        ),
      ),
    );

    await _tap(tester, 'Add New Product');
    expect(tab, HomeTab.inventory);
    expect(opened, ['product']);

    await _tap(tester, 'New Sale');
    expect(tab, HomeTab.sales);
    expect(opened, ['product', 'sale']);

    await _tap(tester, 'New Purchase');
    expect(tab, HomeTab.purchases);
    expect(opened, ['product', 'sale', 'purchase']);

    await _tap(tester, 'New Contact');
    expect(tab, HomeTab.contacts);
    expect(opened, ['product', 'sale', 'purchase', 'contact']);

    await _tap(tester, 'Generate Report');
    expect(tab, HomeTab.reports);
    expect(opened, ['product', 'sale', 'purchase', 'contact']);

    await _tap(tester, 'Store Settings');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Email Settings'), findsOneWidget);
  });
}

Future<void> _tap(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(InkWell, label);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

Never _unused() => throw UnimplementedError();

class _UnusedSales implements SalesRepository {
  @override
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order) =>
      _unused();

  @override
  Future<Either<Failure, SalesInvoice>> createSalesInvoice(
    SalesInvoice invoice,
  ) => _unused();

  @override
  Future<Either<Failure, DeliveryNote>> createDeliveryNote(DeliveryNote note) =>
      _unused();

  @override
  Future<Either<Failure, CreditNote>> createCreditNote(CreditNote note) =>
      _unused();

  @override
  Future<Either<Failure, void>> deleteSalesOrder(String id) => _unused();

  @override
  Future<Either<Failure, void>> deleteSalesInvoice(String id) => _unused();

  @override
  Future<Either<Failure, void>> deleteDeliveryNote(String id) => _unused();

  @override
  Future<Either<Failure, void>> deleteCreditNote(String id) => _unused();

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() => _unused();

  @override
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id) => _unused();

  @override
  Future<Either<Failure, List<SalesInvoice>>> getSalesInvoices() => _unused();

  @override
  Future<Either<Failure, SalesInvoice>> getSalesInvoice(String id) => _unused();

  @override
  Future<Either<Failure, List<DeliveryNote>>> getDeliveryNotes() => _unused();

  @override
  Future<Either<Failure, DeliveryNote>> getDeliveryNote(String id) => _unused();

  @override
  Future<Either<Failure, List<CreditNote>>> getCreditNotes() => _unused();

  @override
  Future<Either<Failure, CreditNote>> getCreditNote(String id) => _unused();

  @override
  Future<Either<Failure, void>> postSalesInvoice(String id) => _unused();

  @override
  Future<Either<Failure, void>> postDeliveryNote(String id) => _unused();

  @override
  Future<Either<Failure, void>> postCreditNote(String id) => _unused();

  @override
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order) =>
      _unused();

  @override
  Future<Either<Failure, SalesInvoice>> updateSalesInvoice(
    SalesInvoice invoice,
  ) => _unused();

  @override
  Future<Either<Failure, DeliveryNote>> updateDeliveryNote(DeliveryNote note) =>
      _unused();

  @override
  Future<Either<Failure, CreditNote>> updateCreditNote(CreditNote note) =>
      _unused();
}

class _UnusedInventory implements InventoryRepository {
  @override
  Future<Either<Failure, Item>> createItem(Item product) => _unused();
  @override
  Future<Either<Failure, Uom>> createUom(Uom uom) => _unused();
  @override
  Future<Either<Failure, Brand>> createBrand(Brand brand) => _unused();
  @override
  Future<Either<Failure, ItemCategory>> createItemCategory(
    ItemCategory category,
  ) => _unused();
  @override
  Future<Either<Failure, InventoryGroup>> createInventoryGroup(
    InventoryGroup group,
  ) => _unused();
  @override
  Future<Either<Failure, TaxMaster>> createTaxMaster(TaxMaster tax) =>
      _unused();
  @override
  Future<Either<Failure, Godown>> createGodown(Godown godown) => _unused();
  @override
  Future<Either<Failure, void>> deleteItem(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteUom(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteBrand(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteItemCategory(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteInventoryGroup(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteTaxMaster(String id) => _unused();
  @override
  Future<Either<Failure, void>> deleteGodown(String id) => _unused();
  @override
  Future<Either<Failure, List<Item>>> getItems() => _unused();
  @override
  Future<Either<Failure, Item>> getItem(String id) => _unused();
  @override
  Future<Either<Failure, List<Uom>>> getUoms() => _unused();
  @override
  Future<Either<Failure, List<Brand>>> getBrands() => _unused();
  @override
  Future<Either<Failure, List<ItemCategory>>> getItemCategories() => _unused();
  @override
  Future<Either<Failure, List<InventoryGroup>>> getInventoryGroups() =>
      _unused();
  @override
  Future<Either<Failure, List<TaxMaster>>> getTaxMasters() => _unused();
  @override
  Future<Either<Failure, List<Godown>>> getGodowns() => _unused();
  @override
  Future<Either<Failure, Item>> updateItem(Item product) => _unused();
  @override
  Future<Either<Failure, Uom>> updateUom(Uom uom) => _unused();
  @override
  Future<Either<Failure, Brand>> updateBrand(Brand brand) => _unused();
  @override
  Future<Either<Failure, ItemCategory>> updateItemCategory(
    ItemCategory category,
  ) => _unused();
  @override
  Future<Either<Failure, InventoryGroup>> updateInventoryGroup(
    InventoryGroup group,
  ) => _unused();
  @override
  Future<Either<Failure, TaxMaster>> updateTaxMaster(TaxMaster tax) =>
      _unused();
  @override
  Future<Either<Failure, Godown>> updateGodown(Godown godown) => _unused();
}

class _UnusedContacts implements ContactRepository {
  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) => _unused();
  @override
  Future<Either<Failure, void>> deleteContact(String id) => _unused();
  @override
  Future<Either<Failure, List<Contact>>> getContacts() => _unused();
  @override
  Future<Either<Failure, Contact>> getContact(String id) => _unused();
  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) => _unused();
}

class _UnusedPurchases implements PurchaseRepository {
  @override
  Future<Either<Failure, PurchaseOrder>> createPurchaseOrder(
    PurchaseOrder order,
  ) => _unused();
  @override
  Future<Either<Failure, void>> deletePurchaseOrder(String id) => _unused();
  @override
  Future<Either<Failure, List<PurchaseOrder>>> getPurchaseOrders() => _unused();
  @override
  Future<Either<Failure, PurchaseOrder>> updatePurchaseOrder(
    PurchaseOrder order,
  ) => _unused();
}
