import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/item_category.dart';
import '../repositories/inventory_repository.dart';

class GetItemCategories {
  final InventoryRepository repository;

  GetItemCategories(this.repository);

  Future<Either<Failure, List<ItemCategory>>> call() async {
    return await repository.getItemCategories();
  }
}

class CreateItemCategory {
  final InventoryRepository repository;

  CreateItemCategory(this.repository);

  Future<Either<Failure, ItemCategory>> call(ItemCategory category) async {
    return await repository.createItemCategory(category);
  }
}

class UpdateItemCategory {
  final InventoryRepository repository;

  UpdateItemCategory(this.repository);

  Future<Either<Failure, ItemCategory>> call(ItemCategory category) async {
    return await repository.updateItemCategory(category);
  }
}

class DeleteItemCategory {
  final InventoryRepository repository;

  DeleteItemCategory(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteItemCategory(id);
  }
}
