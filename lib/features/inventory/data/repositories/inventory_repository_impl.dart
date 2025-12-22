import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../mappers/inventory_mapper.dart';
import '../../domain/entities/item.dart' as entity;
import '../../domain/entities/uom.dart' as entity;
import '../../domain/entities/brand.dart' as entity;
import '../../domain/entities/item_category.dart' as entity;
import '../../domain/entities/inventory_group.dart' as entity;
import '../../domain/entities/tax_master.dart' as entity;
import '../../domain/entities/godown.dart' as entity;
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_data_source.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDataSource remoteDataSource;

  InventoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<entity.Item>>> getItems() async {
    try {
      final models = await remoteDataSource.getItems();
      return Right(models.map((m) => InventoryMapper.itemToEntity(m)).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Item>> getItem(String id) async {
    try {
      final models = await remoteDataSource.getItems();
      final item = models.firstWhere(
        (item) => item.itemId.toString() == id,
        orElse: () => throw ServerException('Product not found'),
      );
      return Right(InventoryMapper.itemToEntity(item));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Product not found'));
    }
  }

  @override
  Future<Either<Failure, entity.Item>> createItem(entity.Item product) async {
    try {
      final resultModel = await remoteDataSource.createItem(InventoryMapper.itemToModel(product));
      return Right(InventoryMapper.itemToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Item>> updateItem(entity.Item product) async {
    try {
      final resultModel = await remoteDataSource.updateItem(InventoryMapper.itemToModel(product));
      return Right(InventoryMapper.itemToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteItem(String id) async {
    try {
      await remoteDataSource.deleteItem(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.Uom>>> getUoms() async {
    try {
      final models = await remoteDataSource.getUoms();
      return Right(models.map((m) => InventoryMapper.uomToEntity(m)).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Uom>> createUom(entity.Uom uom) async {
    try {
      final resultModel = await remoteDataSource.createUom(InventoryMapper.uomToModel(uom));
      return Right(InventoryMapper.uomToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Uom>> updateUom(entity.Uom uom) async {
    try {
      final resultModel = await remoteDataSource.updateUom(InventoryMapper.uomToModel(uom));
      return Right(InventoryMapper.uomToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUom(String id) async {
    try {
      await remoteDataSource.deleteUom(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.Brand>>> getBrands() async {
    try {
      final models = await remoteDataSource.getBrands();
      return Right(models.map((m) => InventoryMapper.brandToEntity(m)!).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Brand>> createBrand(entity.Brand brand) async {
    try {
      final resultModel = await remoteDataSource.createBrand(InventoryMapper.brandToModel(brand)!);
      return Right(InventoryMapper.brandToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Brand>> updateBrand(entity.Brand brand) async {
    try {
      final resultModel = await remoteDataSource.updateBrand(InventoryMapper.brandToModel(brand)!);
      return Right(InventoryMapper.brandToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBrand(String id) async {
    try {
      await remoteDataSource.deleteBrand(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.ItemCategory>>> getItemCategories() async {
    try {
      final models = await remoteDataSource.getItemCategories();
      return Right(models.map((m) => InventoryMapper.itemCategoryToEntity(m)!).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.ItemCategory>> createItemCategory(entity.ItemCategory category) async {
    try {
      final resultModel = await remoteDataSource.createItemCategory(InventoryMapper.itemCategoryToModel(category)!);
      return Right(InventoryMapper.itemCategoryToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.ItemCategory>> updateItemCategory(entity.ItemCategory category) async {
    try {
      final resultModel = await remoteDataSource.updateItemCategory(InventoryMapper.itemCategoryToModel(category)!);
      return Right(InventoryMapper.itemCategoryToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteItemCategory(String id) async {
    try {
      await remoteDataSource.deleteItemCategory(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.InventoryGroup>>> getInventoryGroups() async {
    try {
      final models = await remoteDataSource.getInventoryGroups();
      return Right(models.map((m) => InventoryMapper.inventoryGroupToEntity(m)!).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.InventoryGroup>> createInventoryGroup(entity.InventoryGroup group) async {
    try {
      final resultModel = await remoteDataSource.createInventoryGroup(InventoryMapper.inventoryGroupToModel(group)!);
      return Right(InventoryMapper.inventoryGroupToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.InventoryGroup>> updateInventoryGroup(entity.InventoryGroup group) async {
    try {
      final resultModel = await remoteDataSource.updateInventoryGroup(InventoryMapper.inventoryGroupToModel(group)!);
      return Right(InventoryMapper.inventoryGroupToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteInventoryGroup(String id) async {
    try {
      await remoteDataSource.deleteInventoryGroup(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.TaxMaster>>> getTaxMasters() async {
    try {
      final models = await remoteDataSource.getTaxMasters();
      return Right(models.map((m) => InventoryMapper.taxMasterToEntity(m)!).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.TaxMaster>> createTaxMaster(entity.TaxMaster tax) async {
    try {
      final resultModel = await remoteDataSource.createTaxMaster(InventoryMapper.taxMasterToModel(tax)!);
      return Right(InventoryMapper.taxMasterToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.TaxMaster>> updateTaxMaster(entity.TaxMaster tax) async {
    try {
      final resultModel = await remoteDataSource.updateTaxMaster(InventoryMapper.taxMasterToModel(tax)!);
      return Right(InventoryMapper.taxMasterToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTaxMaster(String id) async {
    try {
      await remoteDataSource.deleteTaxMaster(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, List<entity.Godown>>> getGodowns() async {
    try {
      final models = await remoteDataSource.getGodowns();
      return Right(models.map((m) => InventoryMapper.godownToEntity(m)!).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Godown>> createGodown(entity.Godown godown) async {
    try {
      final resultModel = await remoteDataSource.createGodown(InventoryMapper.godownToModel(godown)!);
      return Right(InventoryMapper.godownToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, entity.Godown>> updateGodown(entity.Godown godown) async {
    try {
      final resultModel = await remoteDataSource.updateGodown(InventoryMapper.godownToModel(godown)!);
      return Right(InventoryMapper.godownToEntity(resultModel)!);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGodown(String id) async {
    try {
      await remoteDataSource.deleteGodown(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }
}
