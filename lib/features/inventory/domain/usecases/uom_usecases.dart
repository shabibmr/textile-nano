import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/uom.dart';
import '../repositories/inventory_repository.dart';

@lazySingleton
class GetUoms {
  final InventoryRepository repository;

  GetUoms(this.repository);

  Future<Either<Failure, List<Uom>>> call() async {
    return await repository.getUoms();
  }
}

@lazySingleton
class CreateUom {
  final InventoryRepository repository;

  CreateUom(this.repository);

  Future<Either<Failure, Uom>> call(Uom uom) async {
    return await repository.createUom(uom);
  }
}

@lazySingleton
class UpdateUom {
  final InventoryRepository repository;

  UpdateUom(this.repository);

  Future<Either<Failure, Uom>> call(Uom uom) async {
    return await repository.updateUom(uom);
  }
}

@lazySingleton
class DeleteUom {
  final InventoryRepository repository;

  DeleteUom(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteUom(id);
  }
}
