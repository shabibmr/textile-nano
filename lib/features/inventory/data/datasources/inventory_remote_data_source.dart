import 'package:dio/dio.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/item.dart';
import '../models/uom.dart';
import '../models/brand.dart';
import '../models/item_category.dart';
import '../models/inventory_group.dart';
import '../models/tax_master.dart';
import '../models/godown.dart';

class InventoryRemoteDataSource {
  final Dio _dio;

  InventoryRemoteDataSource(this._dio);

  // Products
  Future<List<Item>> getItems() async {
    try {
      final response = await _dio.get(ApiConstants.productsEndpoint);
      return (response.data as List)
          .map((json) => Item.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch products');
    }
  }

  Future<Item> createItem(Item product) async {
    try {
      final response = await _dio.post(
        ApiConstants.productsEndpoint,
        data: product.toJson(),
      );
      return Item.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create product');
    }
  }

  Future<Item> updateItem(Item product) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.productsEndpoint}/${product.itemId}',
        data: product.toJson(),
      );
      return Item.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update product');
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _dio.delete('${ApiConstants.productsEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete product');
    }
  }

  // UOMs
  Future<List<Uom>> getUoms() async {
    try {
      final response = await _dio.get(ApiConstants.uomEndpoint);
      return (response.data as List)
          .map((json) => Uom.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch UOMs');
    }
  }

  Future<Uom> createUom(Uom uom) async {
    try {
      final response = await _dio.post(
        ApiConstants.uomEndpoint,
        data: uom.toJson(),
      );
      return Uom.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create UOM');
    }
  }

  Future<Uom> updateUom(Uom uom) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.uomEndpoint}/${uom.uomId}',
        data: uom.toJson(),
      );
      return Uom.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update UOM');
    }
  }

  Future<void> deleteUom(String id) async {
    try {
      await _dio.delete('${ApiConstants.uomEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete UOM');
    }
  }

  // Brands
  Future<List<Brand>> getBrands() async {
    try {
      final response = await _dio.get('/brands'); // Placeholder endpoint
      return (response.data as List).map((json) => Brand.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch brands');
    }
  }

  Future<Brand> createBrand(Brand brand) async {
    try {
      final response = await _dio.post('/brands', data: brand.toJson());
      return Brand.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create brand');
    }
  }

  Future<Brand> updateBrand(Brand brand) async {
    try {
      final response = await _dio.put('/brands/${brand.brandId}', data: brand.toJson());
      return Brand.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update brand');
    }
  }

  Future<void> deleteBrand(String id) async {
    try {
      await _dio.delete('/brands/$id');
    } catch (e) {
      throw ServerException('Failed to delete brand');
    }
  }

  // Item Categories
  Future<List<ItemCategory>> getItemCategories() async {
    try {
      final response = await _dio.get('/item-categories');
      return (response.data as List).map((json) => ItemCategory.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch item categories');
    }
  }

  Future<ItemCategory> createItemCategory(ItemCategory category) async {
    try {
      final response = await _dio.post('/item-categories', data: category.toJson());
      return ItemCategory.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create item category');
    }
  }

  Future<ItemCategory> updateItemCategory(ItemCategory category) async {
    try {
      final response = await _dio.put('/item-categories/${category.categoryId}', data: category.toJson());
      return ItemCategory.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update item category');
    }
  }

  Future<void> deleteItemCategory(String id) async {
    try {
      await _dio.delete('/item-categories/$id');
    } catch (e) {
      throw ServerException('Failed to delete item category');
    }
  }

  // Inventory Groups
  Future<List<InventoryGroup>> getInventoryGroups() async {
    try {
      final response = await _dio.get('/inventory-groups');
      return (response.data as List).map((json) => InventoryGroup.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch inventory groups');
    }
  }

  Future<InventoryGroup> createInventoryGroup(InventoryGroup group) async {
    try {
      final response = await _dio.post('/inventory-groups', data: group.toJson());
      return InventoryGroup.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create inventory group');
    }
  }

  Future<InventoryGroup> updateInventoryGroup(InventoryGroup group) async {
    try {
      final response = await _dio.put('/inventory-groups/${group.groupId}', data: group.toJson());
      return InventoryGroup.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update inventory group');
    }
  }

  Future<void> deleteInventoryGroup(String id) async {
    try {
      await _dio.delete('/inventory-groups/$id');
    } catch (e) {
      throw ServerException('Failed to delete inventory group');
    }
  }

  // Tax Masters
  Future<List<TaxMaster>> getTaxMasters() async {
    try {
      final response = await _dio.get('/tax-masters');
      return (response.data as List).map((json) => TaxMaster.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch tax masters');
    }
  }

  Future<TaxMaster> createTaxMaster(TaxMaster tax) async {
    try {
      final response = await _dio.post('/tax-masters', data: tax.toJson());
      return TaxMaster.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create tax master');
    }
  }

  Future<TaxMaster> updateTaxMaster(TaxMaster tax) async {
    try {
      final response = await _dio.put('/tax-masters/${tax.taxId}', data: tax.toJson());
      return TaxMaster.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update tax master');
    }
  }

  Future<void> deleteTaxMaster(String id) async {
    try {
      await _dio.delete('/tax-masters/$id');
    } catch (e) {
      throw ServerException('Failed to delete tax master');
    }
  }

  // Godowns
  Future<List<Godown>> getGodowns() async {
    try {
      final response = await _dio.get('/godowns');
      return (response.data as List).map((json) => Godown.fromJson(json)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch godowns');
    }
  }

  Future<Godown> createGodown(Godown godown) async {
    try {
      final response = await _dio.post('/godowns', data: godown.toJson());
      return Godown.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create godown');
    }
  }

  Future<Godown> updateGodown(Godown godown) async {
    try {
      final response = await _dio.put('/godowns/${godown.godownId}', data: godown.toJson());
      return Godown.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update godown');
    }
  }

  Future<void> deleteGodown(String id) async {
    try {
      await _dio.delete('/godowns/$id');
    } catch (e) {
      throw ServerException('Failed to delete godown');
    }
  }
}
