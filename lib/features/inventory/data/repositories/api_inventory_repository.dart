import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/godown.dart';
import '../../domain/entities/inventory_group.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/entities/tax_master.dart';
import '../../domain/entities/uom.dart';
import '../../domain/repositories/inventory_repository.dart';

class ApiInventoryRepository implements InventoryRepository {
  final Dio _dio;

  ApiInventoryRepository(this._dio);

  @override
  Future<Either<Failure, List<Item>>> getItems() =>
      _list('/items', itemFromApi);

  @override
  Future<Either<Failure, Item>> getItem(String id) =>
      _one('/items/$id', itemFromApi);

  @override
  Future<Either<Failure, Item>> createItem(Item product) =>
      _post('/items', itemToApi(product), itemFromApi);

  @override
  Future<Either<Failure, Item>> updateItem(Item product) =>
      _put('/items/${product.id}', itemToApi(product), itemFromApi);

  @override
  Future<Either<Failure, void>> deleteItem(String id) => _delete('/items/$id');

  @override
  Future<Either<Failure, List<Uom>>> getUoms() => _list(
    '/uoms',
    uomFromApi,
  );

  @override
  Future<Either<Failure, Uom>> createUom(Uom uom) => _post(
    '/uoms',
    {
      'uom_name': uom.name,
      'uom_symbol': uom.symbol,
      'decimal_points': uom.decimalPoints,
    },
    uomFromApi,
  );

  @override
  Future<Either<Failure, Uom>> updateUom(Uom uom) => _put(
    '/uoms/${uom.id}',
    {'uom_name': uom.name, 'uom_symbol': uom.symbol},
    uomFromApi,
  );

  @override
  Future<Either<Failure, void>> deleteUom(String id) => _delete('/uoms/$id');

  @override
  Future<Either<Failure, List<Brand>>> getBrands() => _list(
    '/brands',
    (json) => Brand(
      id: json['brand_id'] as int?,
      name: json['brand_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, Brand>> createBrand(Brand brand) => _post(
    '/brands',
    {'brand_name': brand.name},
    (json) => Brand(
      id: json['brand_id'] as int?,
      name: json['brand_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, Brand>> updateBrand(Brand brand) => _put(
    '/brands/${brand.id}',
    {'brand_name': brand.name},
    (json) => Brand(
      id: json['brand_id'] as int?,
      name: json['brand_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, void>> deleteBrand(String id) =>
      _delete('/brands/$id');

  @override
  Future<Either<Failure, List<ItemCategory>>> getItemCategories() => _list(
    '/item-categories',
    (json) => ItemCategory(
      id: json['category_id'] as int?,
      name: json['category_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, ItemCategory>> createItemCategory(
    ItemCategory category,
  ) => _post(
    '/item-categories',
    {'category_name': category.name},
    (json) => ItemCategory(
      id: json['category_id'] as int?,
      name: json['category_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, ItemCategory>> updateItemCategory(
    ItemCategory category,
  ) => _put(
    '/item-categories/${category.id}',
    {'category_name': category.name},
    (json) => ItemCategory(
      id: json['category_id'] as int?,
      name: json['category_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, void>> deleteItemCategory(String id) =>
      _delete('/item-categories/$id');

  @override
  Future<Either<Failure, List<InventoryGroup>>> getInventoryGroups() =>
      _list('/inventory-groups', inventoryGroupFromApi);

  @override
  Future<Either<Failure, InventoryGroup>> createInventoryGroup(
    InventoryGroup group,
  ) => _post(
    '/inventory-groups',
    inventoryGroupToApi(group),
    inventoryGroupFromApi,
  );

  @override
  Future<Either<Failure, InventoryGroup>> updateInventoryGroup(
    InventoryGroup group,
  ) => _put(
    '/inventory-groups/${group.id}',
    inventoryGroupToApi(group),
    inventoryGroupFromApi,
  );

  @override
  Future<Either<Failure, void>> deleteInventoryGroup(String id) =>
      _delete('/inventory-groups/$id');

  @override
  Future<Either<Failure, List<TaxMaster>>> getTaxMasters() =>
      _list('/tax-masters', taxFromApi);

  @override
  Future<Either<Failure, TaxMaster>> createTaxMaster(TaxMaster tax) =>
      _post('/tax-masters', taxToApi(tax), taxFromApi);

  @override
  Future<Either<Failure, TaxMaster>> updateTaxMaster(TaxMaster tax) =>
      _put('/tax-masters/${tax.id}', taxToApi(tax), taxFromApi);

  @override
  Future<Either<Failure, void>> deleteTaxMaster(String id) =>
      _delete('/tax-masters/$id');

  @override
  Future<Either<Failure, List<Godown>>> getGodowns() =>
      _list('/godowns', godownFromApi);

  @override
  Future<Either<Failure, Godown>> createGodown(Godown godown) =>
      _post('/godowns', godownToApi(godown), godownFromApi);

  @override
  Future<Either<Failure, Godown>> updateGodown(Godown godown) =>
      _put('/godowns/${godown.id}', godownToApi(godown), godownFromApi);

  @override
  Future<Either<Failure, void>> deleteGodown(String id) =>
      _delete('/godowns/$id');

  Future<Either<Failure, List<T>>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) map,
  ) async {
    try {
      final response = await _dio.get(path);
      final rows = response.data as List;
      return Right(
        rows.map((row) => map(Map<String, dynamic>.from(row))).toList(),
      );
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, T>> _one<T>(
    String path,
    T Function(Map<String, dynamic>) map,
  ) async {
    try {
      final response = await _dio.get(path);
      return Right(map(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) map,
  ) async {
    try {
      final response = await _dio.post(path, data: body);
      return Right(map(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, T>> _put<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) map,
  ) async {
    try {
      final response = await _dio.put(path, data: body);
      return Right(map(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, void>> _delete(String path) async {
    try {
      await _dio.delete(path);
      return const Right(null);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }
}

Item itemFromApi(Map<String, dynamic> json) {
  Map<String, dynamic>? nested(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;
  final group = nested(json['group']);
  final category = nested(json['category']);
  final brand = nested(json['brand']);
  final tax = nested(json['tax']);
  final uom = nested(json['defaultUom']);
  final openingDate = json['opening_balance_date'] ?? json['openingBalanceDate'];
  return Item(
    id: _intOf(json['item_id'] ?? json['itemId']),
    name: '${json['item_name'] ?? json['itemName'] ?? ''}',
    nameLocal: _stringOf(json['item_name_local'] ?? json['itemNameLocal']),
    code: _stringOf(json['item_code'] ?? json['itemCode']),
    skuCode: _stringOf(json['sku_code'] ?? json['skuCode']),
    barcode: _stringOf(json['barcode']),
    description: _stringOf(json['description']),
    hsnCode: _stringOf(json['hsn_code'] ?? json['hsnCode']),
    group: group == null ? null : inventoryGroupFromApi(group),
    category: category == null
        ? null
        : ItemCategory(
            id: _intOf(category['category_id'] ?? category['categoryId']),
            name: _stringOf(category['category_name'] ?? category['categoryName']),
          ),
    brand: brand == null
        ? null
        : Brand(
            id: _intOf(brand['brand_id'] ?? brand['brandId']),
            name: _stringOf(brand['brand_name'] ?? brand['brandName']),
          ),
    defaultUom: uom == null ? null : uomFromApi(uom),
    tax: tax == null ? null : taxFromApi(tax),
    standardCost: _doubleOf(json['std_cost'] ?? json['stdCost']),
    defaultPrice: _doubleOf(json['default_price'] ?? json['defaultPrice']),
    reorderLevel: _doubleOf(json['reorder_level'] ?? json['reorderLevel']),
    openingBalanceDate: openingDate == null
        ? null
        : '$openingDate'.split('T').first,
    openingBalanceQuantity: _doubleOf(
      json['opening_balance_quantity'] ?? json['openingBalanceQuantity'],
    ),
    openingBalanceValue: _doubleOf(
      json['opening_balance_value'] ?? json['openingBalanceValue'],
    ),
    quantityOnHand:
        _doubleOf(json['quantity_on_hand'] ?? json['quantityOnHand']) ?? 0,
    shelfLifeDays: _intOf(json['shelf_life_days'] ?? json['shelfLifeDays']),
    warrantyDays: _intOf(json['warranty_days'] ?? json['warrantyDays']),
    weight: _doubleOf(json['weight']),
    isSalesItem: _boolOf(json['is_sales_item'] ?? json['isSalesItem'], true),
    isPurchaseItem: _boolOf(
      json['is_purchase_item'] ?? json['isPurchaseItem'],
      true,
    ),
    displayImageUrl: _stringOf(
      json['display_image_url'] ?? json['displayImageUrl'],
    ),
  );
}

Map<String, dynamic> itemToApi(Item product) {
  return {
    'item_name': product.name,
    'item_code': product.code,
    'sku_code': product.skuCode,
    'description': product.description,
    'item_name_local': product.nameLocal,
    'barcode': product.barcode,
    'hsn_code': product.hsnCode,
    'default_price': product.defaultPrice,
    'std_cost': product.standardCost,
    'default_uom_id': product.defaultUom?.id,
    'group_id': product.group?.id,
    'category_id': product.category?.id,
    'brand_id': product.brand?.id,
    'tax_id': product.tax?.id,
    'reorder_level': product.reorderLevel,
    'opening_balance_date': product.openingBalanceDate,
    'opening_balance_quantity': product.openingBalanceQuantity,
    'opening_balance_value': product.openingBalanceValue,
    'shelf_life_days': product.shelfLifeDays,
    'warranty_days': product.warrantyDays,
    'weight': product.weight,
    'display_image_url': product.displayImageUrl,
    'is_sales_item': product.isSalesItem,
    'is_purchase_item': product.isPurchaseItem,
  };
}

Uom uomFromApi(Map<String, dynamic> json) => Uom(
  id: _intOf(json['uom_id'] ?? json['uomId']),
  name: '${json['uom_name'] ?? json['uomName'] ?? ''}',
  symbol: '${json['uom_symbol'] ?? json['uomSymbol'] ?? ''}',
  decimalPoints: _intOf(json['decimal_points'] ?? json['decimalPoints']) ?? 0,
);

TaxMaster taxFromApi(Map<String, dynamic> json) => TaxMaster(
  id: _intOf(json['tax_id'] ?? json['taxId']),
  taxName: _stringOf(json['tax_name'] ?? json['taxName']),
  taxRate: _doubleOf(json['total_rate'] ?? json['totalRate']),
);

Map<String, dynamic> taxToApi(TaxMaster tax) => {
  'tax_name': tax.taxName,
  'total_rate': tax.taxRate,
};

Godown godownFromApi(Map<String, dynamic> json) => Godown(
  id: _intOf(json['godown_id'] ?? json['godownId']),
  godownName: _stringOf(json['godown_name'] ?? json['godownName']),
  address: _stringOf(json['location_name'] ?? json['locationName']),
  isDefault: json['default'] == true,
);

Map<String, dynamic> godownToApi(Godown godown) => {
  'godown_name': godown.godownName,
  'location_name': godown.address,
};

InventoryGroup inventoryGroupFromApi(Map<String, dynamic> json) {
  final parentId = _intOf(json['parent_group_id'] ?? json['parentGroupId']);
  return InventoryGroup(
    id: _intOf(json['group_id'] ?? json['groupId']),
    name: _stringOf(json['group_name'] ?? json['groupName']),
    parent: parentId == null ? null : InventoryGroup(id: parentId),
  );
}

Map<String, dynamic> inventoryGroupToApi(InventoryGroup group) {
  return {'group_name': group.name, 'parent_group_id': group.parent?.id};
}

int? _intOf(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse('$value');
}

String? _stringOf(Object? value) {
  if (value == null) return null;
  final text = '$value'.trim();
  return text.isEmpty ? null : text;
}

double? _doubleOf(Object? value) {
  if (value is num) return value.toDouble();
  if (value == null || value == '') return null;
  return double.tryParse('$value');
}

bool _boolOf(Object? value, bool fallback) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value == 'true' || value == '1') return true;
  if (value == 'false' || value == '0') return false;
  return fallback;
}
