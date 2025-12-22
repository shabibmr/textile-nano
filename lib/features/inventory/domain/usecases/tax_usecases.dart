import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/tax_master.dart';
import '../repositories/inventory_repository.dart';

class GetTaxMasters {
  final InventoryRepository repository;

  GetTaxMasters(this.repository);

  Future<Either<Failure, List<TaxMaster>>> call() async {
    return await repository.getTaxMasters();
  }
}

class CreateTaxMaster {
  final InventoryRepository repository;

  CreateTaxMaster(this.repository);

  Future<Either<Failure, TaxMaster>> call(TaxMaster tax) async {
    return await repository.createTaxMaster(tax);
  }
}

class UpdateTaxMaster {
  final InventoryRepository repository;

  UpdateTaxMaster(this.repository);

  Future<Either<Failure, TaxMaster>> call(TaxMaster tax) async {
    return await repository.updateTaxMaster(tax);
  }
}

class DeleteTaxMaster {
  final InventoryRepository repository;

  DeleteTaxMaster(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteTaxMaster(id);
  }
}
