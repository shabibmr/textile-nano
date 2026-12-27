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
  Future<Either<Failure, List<Item>>> getItems() => _list(
    '/items',
    (json) => Item(
      id: (json['item_id'] ?? json['itemId']) as int?,
      name: '${json['item_name'] ?? json['itemName'] ?? ''}',
      code: (json['item_code'] ?? json['itemCode']) as String?,
      skuCode: (json['sku_code'] ?? json['skuCode']) as String?,
    ),
  );

  @override
  Future<Either<Failure, Item>> getItem(String id) => _one(
    '/items/$id',
    (json) => Item(
      id: json['item_id'] as int?,
      name: '${json['item_name'] ?? ''}',
      code: json['item_code'] as String?,
    ),
  );

  @override
  Future<Either<Failure, Item>> createItem(Item product) => _post(
    '/items',
    {
      'item_name': product.name,
      'item_code': product.code,
      'sku_code': product.skuCode,
    },
    (json) =>
        Item(id: json['item_id'] as int?, name: '${json['item_name'] ?? ''}'),
  );

  @override
  Future<Either<Failure, Item>> updateItem(Item product) => _put(
    '/items/${product.id}',
    {'item_name': product.name, 'item_code': product.code},
    (json) =>
        Item(id: json['item_id'] as int?, name: '${json['item_name'] ?? ''}'),
  );

  @override
  Future<Either<Failure, void>> deleteItem(String id) => _delete('/items/$id');

  @override
  Future<Either<Failure, List<Uom>>> getUoms() => _list(
    '/uoms',
    (json) => Uom(
      id: json['uom_id'] as int?,
      name: '${json['uom_name'] ?? ''}',
      symbol: '${json['uom_symbol'] ?? ''}',
      decimalPoints: json['decimal_points'] as int? ?? 0,
    ),
  );

  @override
  Future<Either<Failure, Uom>> createUom(Uom uom) => _post(
    '/uoms',
    {
      'uom_name': uom.name,
      'uom_symbol': uom.symbol,
      'decimal_points': uom.decimalPoints,
    },
    (json) => Uom(
      id: json['uom_id'] as int?,
      name: '${json['uom_name'] ?? ''}',
      symbol: '${json['uom_symbol'] ?? ''}',
    ),
  );

  @override
  Future<Either<Failure, Uom>> updateUom(Uom uom) => _put(
    '/uoms/${uom.id}',
    {'uom_name': uom.name, 'uom_symbol': uom.symbol},
    (json) => Uom(
      id: json['uom_id'] as int?,
      name: '${json['uom_name'] ?? ''}',
      symbol: '${json['uom_symbol'] ?? ''}',
    ),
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
  Future<Either<Failure, List<TaxMaster>>> getTaxMasters() => _list(
    '/tax-masters',
    (json) => TaxMaster(
      id: json['tax_id'] as int?,
      taxName: json['tax_name'] as String?,
      taxRate: double.tryParse('${json['total_rate'] ?? ''}'),
    ),
  );

  @override
  Future<Either<Failure, TaxMaster>> createTaxMaster(TaxMaster tax) => _post(
    '/tax-masters',
    {'tax_name': tax.taxName, 'total_rate': tax.taxRate},
    (json) => TaxMaster(
      id: json['tax_id'] as int?,
      taxName: json['tax_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, TaxMaster>> updateTaxMaster(TaxMaster tax) => _put(
    '/tax-masters/${tax.id}',
    {'tax_name': tax.taxName, 'total_rate': tax.taxRate},
    (json) => TaxMaster(
      id: json['tax_id'] as int?,
      taxName: json['tax_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, void>> deleteTaxMaster(String id) =>
      _delete('/tax-masters/$id');

  @override
  Future<Either<Failure, List<Godown>>> getGodowns() => _list(
    '/godowns',
    (json) => Godown(
      id: json['godown_id'] as int?,
      godownName: json['godown_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, Godown>> createGodown(Godown godown) => _post(
    '/godowns',
    {'godown_name': godown.godownName},
    (json) => Godown(
      id: json['godown_id'] as int?,
      godownName: json['godown_name'] as String?,
    ),
  );

  @override
  Future<Either<Failure, Godown>> updateGodown(Godown godown) => _put(
    '/godowns/${godown.id}',
    {'godown_name': godown.godownName},
    (json) => Godown(
      id: json['godown_id'] as int?,
      godownName: json['godown_name'] as String?,
    ),
  );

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
  return '$value';
}
