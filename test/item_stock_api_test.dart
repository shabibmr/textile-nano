import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/inventory/domain/entities/godown.dart';
import 'package:algo_tailor/features/inventory/domain/entities/item.dart';
import 'package:algo_tailor/features/inventory/domain/entities/tax_master.dart';
import 'package:algo_tailor/features/inventory/domain/entities/uom.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads on-hand quantity, reorder level, and opening stock', () {
    final item = itemFromApi({
      'itemId': 7,
      'itemName': 'Silk',
      'reorderLevel': '5.00',
      'openingBalanceDate': '2026-01-01T00:00:00.000Z',
      'openingBalanceQuantity': '12.5000',
      'openingBalanceValue': '100.00',
      'quantityOnHand': 8.5,
      'barcode': '123',
      'hsnCode': '5208',
      'itemNameLocal': 'حرير',
      'shelfLifeDays': 30,
      'warrantyDays': '90',
      'weight': '0.25',
      'displayImageUrl': 'https://shop.test/silk.jpg',
      'defaultUom': {'uomId': 1, 'uomName': 'Meter', 'uomSymbol': 'm'},
    });

    expect(item.quantityOnHand, 8.5);
    expect(item.reorderLevel, 5);
    expect(item.isLowStock, isFalse);
    expect(item.openingBalanceDate, '2026-01-01');
    expect(item.openingBalanceQuantity, 12.5);
    expect(item.openingBalanceValue, 100);
    expect(item.barcode, '123');
    expect(item.hsnCode, '5208');
    expect(item.nameLocal, 'حرير');
    expect(item.shelfLifeDays, 30);
    expect(item.warrantyDays, 90);
    expect(item.weight, 0.25);
    expect(item.displayImageUrl, 'https://shop.test/silk.jpg');
    expect(item.stockLabel, '8.5 in stock');
    expect(item.defaultUom?.symbol, 'm');
  });

  test('an item at its reorder level is low stock', () {
    final item = itemFromApi({
      'item_id': 1,
      'item_name': 'Cotton',
      'reorder_level': 4,
      'quantity_on_hand': '4',
    });

    expect(item.isLowStock, isTrue);
    expect(item.stockLabel, '4 in stock');
  });

  test('sends the stock fields the product form edits', () {
    const item = Item(
      name: 'Silk',
      reorderLevel: 5,
      openingBalanceDate: '2026-01-01',
      openingBalanceQuantity: 12,
      openingBalanceValue: 100,
      barcode: '123',
      hsnCode: '5208',
      nameLocal: 'حرير',
      shelfLifeDays: 30,
      warrantyDays: 90,
      weight: 0.25,
      displayImageUrl: 'https://shop.test/silk.jpg',
      defaultUom: Uom(id: 1, name: 'Meter', symbol: 'm'),
    );

    expect(itemToApi(item), {
      'item_name': 'Silk',
      'item_code': null,
      'sku_code': null,
      'description': null,
      'item_name_local': 'حرير',
      'barcode': '123',
      'hsn_code': '5208',
      'default_price': null,
      'std_cost': null,
      'default_uom_id': 1,
      'group_id': null,
      'category_id': null,
      'brand_id': null,
      'tax_id': null,
      'reorder_level': 5,
      'opening_balance_date': '2026-01-01',
      'opening_balance_quantity': 12,
      'opening_balance_value': 100,
      'shelf_life_days': 30,
      'warranty_days': 90,
      'weight': 0.25,
      'display_image_url': 'https://shop.test/silk.jpg',
      'is_sales_item': true,
      'is_purchase_item': true,
    });
  });

  test('reads and writes a godown', () {
    final godown = godownFromApi({
      'godownId': 3,
      'godownName': 'Main',
      'locationName': 'Shop floor',
    });

    expect(godown.id, 3);
    expect(godown.godownName, 'Main');
    expect(godown.address, 'Shop floor');
    expect(
      godownToApi(const Godown(godownName: 'Main', address: 'Shop floor')),
      {'godown_name': 'Main', 'location_name': 'Shop floor'},
    );
  });

  test('reads and writes a tax', () {
    final tax = taxFromApi({
      'taxId': 2,
      'taxName': 'VAT',
      'totalRate': '5.00',
    });

    expect(tax.id, 2);
    expect(tax.taxName, 'VAT');
    expect(tax.taxRate, 5);
    expect(
      taxToApi(const TaxMaster(taxName: 'VAT', taxRate: 5)),
      {'tax_name': 'VAT', 'total_rate': 5},
    );
  });
}
