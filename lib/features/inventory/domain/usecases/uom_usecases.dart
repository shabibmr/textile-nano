import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/uom.dart';
import '../repositories/inventory_repository.dart';

class GetUoms {
  final InventoryRepository repository;

  GetUoms(this.repository);

  Future<Either<Failure, List<Uom>>> call() async {
    return await repository.getUoms();
  }
}

class CreateUom {
  final InventoryRepository repository;

  CreateUom(this.repository);

  Future<Either<Failure, Uom>> call(Uom uom) async {
    return await repository.createUom(uom);
  }
}

class UpdateUom {
  final InventoryRepository repository;

  UpdateUom(this.repository);

  Future<Either<Failure, Uom>> call(Uom uom) async {
    return await repository.updateUom(uom);
  }
}

class DeleteUom {
  final InventoryRepository repository;

  DeleteUom(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteUom(id);
  }
}
