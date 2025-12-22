import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/godown.dart';
import '../repositories/inventory_repository.dart';

class GetGodowns {
  final InventoryRepository repository;

  GetGodowns(this.repository);

  Future<Either<Failure, List<Godown>>> call() async {
    return await repository.getGodowns();
  }
}

class CreateGodown {
  final InventoryRepository repository;

  CreateGodown(this.repository);

  Future<Either<Failure, Godown>> call(Godown godown) async {
    return await repository.createGodown(godown);
  }
}

class UpdateGodown {
  final InventoryRepository repository;

  UpdateGodown(this.repository);

  Future<Either<Failure, Godown>> call(Godown godown) async {
    return await repository.updateGodown(godown);
  }
}

class DeleteGodown {
  final InventoryRepository repository;

  DeleteGodown(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteGodown(id);
  }
}
