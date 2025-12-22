import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/brand.dart';
import '../repositories/inventory_repository.dart';

class GetBrands {
  final InventoryRepository repository;

  GetBrands(this.repository);

  Future<Either<Failure, List<Brand>>> call() async {
    return await repository.getBrands();
  }
}

class CreateBrand {
  final InventoryRepository repository;

  CreateBrand(this.repository);

  Future<Either<Failure, Brand>> call(Brand brand) async {
    return await repository.createBrand(brand);
  }
}

class UpdateBrand {
  final InventoryRepository repository;

  UpdateBrand(this.repository);

  Future<Either<Failure, Brand>> call(Brand brand) async {
    return await repository.updateBrand(brand);
  }
}

class DeleteBrand {
  final InventoryRepository repository;

  DeleteBrand(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteBrand(id);
  }
}
