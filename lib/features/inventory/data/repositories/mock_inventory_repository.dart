import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/uom.dart';
import '../../domain/entities/brand.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/entities/inventory_group.dart';
import '../../domain/entities/tax_master.dart';
import '../../domain/entities/godown.dart';
import '../../domain/repositories/inventory_repository.dart';

class MockInventoryRepository implements InventoryRepository {
  final List<Uom> _uoms = [
    const Uom(id: 1, name: 'Meter', symbol: 'MTR', decimalPoints: 2),
    const Uom(id: 2, name: 'Spool', symbol: 'SPL', decimalPoints: 0),
    const Uom(id: 3, name: 'Unit', symbol: 'UNT', decimalPoints: 0),
    const Uom(id: 4, name: 'Kilogram', symbol: 'KG', decimalPoints: 3),
  ];

  final List<Brand> _brands = [
    const Brand(id: 1, name: 'Premium Cotton Co.'),
    const Brand(id: 2, name: 'Silk Masters'),
    const Brand(id: 3, name: 'Textile Pro'),
  ];

  final List<ItemCategory> _categories = [
    const ItemCategory(id: 1, name: 'Fabrics'),
    const ItemCategory(id: 2, name: 'Threads'),
    const ItemCategory(id: 3, name: 'Finished Goods'),
  ];

  final List<InventoryGroup> _groups = [
    const InventoryGroup(id: 1, name: 'Raw Materials'),
    const InventoryGroup(id: 2, name: 'Work In Progress'),
    const InventoryGroup(id: 3, name: 'Final Products'),
  ];

  final List<TaxMaster> _taxes = [
    const TaxMaster(id: 1, taxName: 'GST 5%', taxRate: 5.0, cgstRate: 2.5, sgstRate: 2.5),
    const TaxMaster(id: 2, taxName: 'GST 12%', taxRate: 12.0, cgstRate: 6.0, sgstRate: 6.0),
    const TaxMaster(id: 3, taxName: 'GST 18%', taxRate: 18.0, cgstRate: 9.0, sgstRate: 9.0),
  ];

  final List<Godown> _godowns = [
    const Godown(id: 1, godownName: 'Main Warehouse', address: '123 Textile Ave', isDefault: true),
    const Godown(id: 2, godownName: 'South Branch', address: '456 Fabric Rd'),
  ];

  late final List<Item> _items;

  MockInventoryRepository() {
    _items = [
      Item(
        id: 1,
        name: 'Cotton Fabric',
        description: 'High quality cotton fabric',
        defaultUom: _uoms[0],
        brand: _brands[0],
        category: _categories[0],
        group: _groups[0],
        tax: _taxes[0],
        defaultPrice: 15.0,
        standardCost: 10.0,
        skuCode: 'COT-001',
        isSalesItem: true,
        isPurchaseItem: true,
        isActive: true,
      ),
      Item(
        id: 2,
        name: 'Silk Thread',
        description: 'Pure silk thread',
        defaultUom: _uoms[1],
        brand: _brands[1],
        category: _categories[1],
        group: _groups[0],
        tax: _taxes[0],
        defaultPrice: 5.0,
        standardCost: 3.0,
        skuCode: 'SLK-001',
        isSalesItem: true,
        isPurchaseItem: true,
        isActive: true,
      ),
      Item(
        id: 3,
        name: 'Cotton Shirt',
        description: 'Ready to wear cotton shirt',
        defaultUom: _uoms[2],
        brand: _brands[0],
        category: _categories[2],
        group: _groups[2],
        tax: _taxes[2],
        defaultPrice: 45.0,
        standardCost: 20.0,
        skuCode: 'SHRT-001',
        isSalesItem: true,
        isPurchaseItem: false,
        isActive: true,
      ),
    ];
  }

  @override
  Future<Either<Failure, List<Item>>> getItems() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_items);
  }

  @override
  Future<Either<Failure, Item>> getItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      final item = _items.firstWhere((p) => p.id.toString() == id);
      return Right(item);
    } catch (e) {
      return Left(ServerFailure('Item not found'));
    }
  }

  @override
  Future<Either<Failure, Item>> createItem(Item item) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newItem = item.copyWith(id: _items.length + 1);
    _items.add(newItem);
    return Right(newItem);
  }

  @override
  Future<Either<Failure, Item>> updateItem(Item item) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _items.indexWhere((p) => p.id == item.id);
    if (index != -1) {
      _items[index] = item;
      return Right(item);
    }
    return Left(ServerFailure('Item not found'));
  }

  @override
  Future<Either<Failure, void>> deleteItem(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _items.removeWhere((p) => p.id.toString() == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<Uom>>> getUoms() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_uoms);
  }

  @override
  Future<Either<Failure, Uom>> createUom(Uom uom) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newUom = uom.copyWith(id: _uoms.length + 1);
    _uoms.add(newUom);
    return Right(newUom);
  }

  @override
  Future<Either<Failure, Uom>> updateUom(Uom uom) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _uoms.indexWhere((u) => u.id == uom.id);
    if (index != -1) {
      _uoms[index] = uom;
      return Right(uom);
    }
    return Left(ServerFailure('UOM not found'));
  }

  @override
  Future<Either<Failure, void>> deleteUom(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _uoms.removeWhere((u) => u.id.toString() == id);
    return const Right(null);
  }

  // Brands
  @override
  Future<Either<Failure, List<Brand>>> getBrands() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_brands);
  }

  @override
  Future<Either<Failure, Brand>> createBrand(Brand brand) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newBrand = brand.copyWith(id: _brands.length + 1);
    _brands.add(newBrand);
    return Right(newBrand);
  }

  @override
  Future<Either<Failure, Brand>> updateBrand(Brand brand) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _brands.indexWhere((b) => b.id == brand.id);
    if (index != -1) {
      _brands[index] = brand;
      return Right(brand);
    }
    return Left(ServerFailure('Brand not found'));
  }

  @override
  Future<Either<Failure, void>> deleteBrand(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _brands.removeWhere((b) => b.id.toString() == id);
    return const Right(null);
  }

  // Item Categories
  @override
  Future<Either<Failure, List<ItemCategory>>> getItemCategories() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_categories);
  }

  @override
  Future<Either<Failure, ItemCategory>> createItemCategory(ItemCategory category) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newCategory = category.copyWith(id: _categories.length + 1);
    _categories.add(newCategory);
    return Right(newCategory);
  }

  @override
  Future<Either<Failure, ItemCategory>> updateItemCategory(ItemCategory category) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      return Right(category);
    }
    return Left(ServerFailure('Category not found'));
  }

  @override
  Future<Either<Failure, void>> deleteItemCategory(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _categories.removeWhere((c) => c.id.toString() == id);
    return const Right(null);
  }

  // Inventory Groups
  @override
  Future<Either<Failure, List<InventoryGroup>>> getInventoryGroups() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_groups);
  }

  @override
  Future<Either<Failure, InventoryGroup>> createInventoryGroup(InventoryGroup group) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newGroup = group.copyWith(id: _groups.length + 1);
    _groups.add(newGroup);
    return Right(newGroup);
  }

  @override
  Future<Either<Failure, InventoryGroup>> updateInventoryGroup(InventoryGroup group) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _groups.indexWhere((g) => g.id == group.id);
    if (index != -1) {
      _groups[index] = group;
      return Right(group);
    }
    return Left(ServerFailure('Group not found'));
  }

  @override
  Future<Either<Failure, void>> deleteInventoryGroup(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _groups.removeWhere((g) => g.id.toString() == id);
    return const Right(null);
  }

  // Tax Masters
  @override
  Future<Either<Failure, List<TaxMaster>>> getTaxMasters() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_taxes);
  }

  @override
  Future<Either<Failure, TaxMaster>> createTaxMaster(TaxMaster tax) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newTax = tax.copyWith(id: _taxes.length + 1);
    _taxes.add(newTax);
    return Right(newTax);
  }

  @override
  Future<Either<Failure, TaxMaster>> updateTaxMaster(TaxMaster tax) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _taxes.indexWhere((t) => t.id == tax.id);
    if (index != -1) {
      _taxes[index] = tax;
      return Right(tax);
    }
    return Left(ServerFailure('Tax not found'));
  }

  @override
  Future<Either<Failure, void>> deleteTaxMaster(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _taxes.removeWhere((t) => t.id.toString() == id);
    return const Right(null);
  }

  // Godowns
  @override
  Future<Either<Failure, List<Godown>>> getGodowns() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Right(_godowns);
  }

  @override
  Future<Either<Failure, Godown>> createGodown(Godown godown) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newGodown = godown.copyWith(id: _godowns.length + 1);
    _godowns.add(newGodown);
    return Right(newGodown);
  }

  @override
  Future<Either<Failure, Godown>> updateGodown(Godown godown) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _godowns.indexWhere((g) => g.id == godown.id);
    if (index != -1) {
      _godowns[index] = godown;
      return Right(godown);
    }
    return Left(ServerFailure('Godown not found'));
  }

  @override
  Future<Either<Failure, void>> deleteGodown(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _godowns.removeWhere((g) => g.id.toString() == id);
    return const Right(null);
  }
}
