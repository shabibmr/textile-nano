import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/item.dart';
import '../repositories/inventory_repository.dart';

class GetItems {
  final InventoryRepository repository;

  GetItems(this.repository);

  Future<Either<Failure, List<Item>>> call() async {
    return await repository.getItems();
  }
}

class GetItem {
  final InventoryRepository repository;

  GetItem(this.repository);

  Future<Either<Failure, Item>> call(String id) async {
    return await repository.getItem(id);
  }
}

class CreateItem {
  final InventoryRepository repository;

  CreateItem(this.repository);

  Future<Either<Failure, Item>> call(Item item) async {
    return await repository.createItem(item);
  }
}

class UpdateItem {
  final InventoryRepository repository;

  UpdateItem(this.repository);

  Future<Either<Failure, Item>> call(Item item) async {
    return await repository.updateItem(item);
  }
}

class DeleteItem {
  final InventoryRepository repository;

  DeleteItem(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteItem(id);
  }
}
