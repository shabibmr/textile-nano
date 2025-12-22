import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/item.dart';
import '../entities/uom.dart';
import '../entities/brand.dart';
import '../entities/item_category.dart';
import '../entities/inventory_group.dart';
import '../entities/tax_master.dart';
import '../entities/godown.dart';

abstract class InventoryRepository {
  // Products
  Future<Either<Failure, List<Item>>> getItems();
  Future<Either<Failure, Item>> getItem(String id);
  Future<Either<Failure, Item>> createItem(Item product);
  Future<Either<Failure, Item>> updateItem(Item product);
  Future<Either<Failure, void>> deleteItem(String id);

  // UOMs
  Future<Either<Failure, List<Uom>>> getUoms();
  Future<Either<Failure, Uom>> createUom(Uom uom);
  Future<Either<Failure, Uom>> updateUom(Uom uom);
  Future<Either<Failure, void>> deleteUom(String id);

  // Brands
  Future<Either<Failure, List<Brand>>> getBrands();
  Future<Either<Failure, Brand>> createBrand(Brand brand);
  Future<Either<Failure, Brand>> updateBrand(Brand brand);
  Future<Either<Failure, void>> deleteBrand(String id);

  // Item Categories
  Future<Either<Failure, List<ItemCategory>>> getItemCategories();
  Future<Either<Failure, ItemCategory>> createItemCategory(ItemCategory category);
  Future<Either<Failure, ItemCategory>> updateItemCategory(ItemCategory category);
  Future<Either<Failure, void>> deleteItemCategory(String id);

  // Inventory Groups
  Future<Either<Failure, List<InventoryGroup>>> getInventoryGroups();
  Future<Either<Failure, InventoryGroup>> createInventoryGroup(InventoryGroup group);
  Future<Either<Failure, InventoryGroup>> updateInventoryGroup(InventoryGroup group);
  Future<Either<Failure, void>> deleteInventoryGroup(String id);

  // Tax Masters
  Future<Either<Failure, List<TaxMaster>>> getTaxMasters();
  Future<Either<Failure, TaxMaster>> createTaxMaster(TaxMaster tax);
  Future<Either<Failure, TaxMaster>> updateTaxMaster(TaxMaster tax);
  Future<Either<Failure, void>> deleteTaxMaster(String id);

  // Godowns
  Future<Either<Failure, List<Godown>>> getGodowns();
  Future<Either<Failure, Godown>> createGodown(Godown godown);
  Future<Either<Failure, Godown>> updateGodown(Godown godown);
  Future<Either<Failure, void>> deleteGodown(String id);
}
