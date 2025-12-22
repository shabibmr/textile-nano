import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/inventory_group.dart';
import '../repositories/inventory_repository.dart';

class GetInventoryGroups {
  final InventoryRepository repository;

  GetInventoryGroups(this.repository);

  Future<Either<Failure, List<InventoryGroup>>> call() async {
    return await repository.getInventoryGroups();
  }
}

class CreateInventoryGroup {
  final InventoryRepository repository;

  CreateInventoryGroup(this.repository);

  Future<Either<Failure, InventoryGroup>> call(InventoryGroup group) async {
    return await repository.createInventoryGroup(group);
  }
}

class UpdateInventoryGroup {
  final InventoryRepository repository;

  UpdateInventoryGroup(this.repository);

  Future<Either<Failure, InventoryGroup>> call(InventoryGroup group) async {
    return await repository.updateInventoryGroup(group);
  }
}

class DeleteInventoryGroup {
  final InventoryRepository repository;

  DeleteInventoryGroup(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteInventoryGroup(id);
  }
}
