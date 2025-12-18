import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product.dart';
import '../entities/uom.dart';

abstract class InventoryRepository {
  // Products
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProduct(String id);
  Future<Either<Failure, Product>> createProduct(Product product);
  Future<Either<Failure, Product>> updateProduct(Product product);
  Future<Either<Failure, void>> deleteProduct(String id);

  // UOMs
  Future<Either<Failure, List<Uom>>> getUoms();
  Future<Either<Failure, Uom>> createUom(Uom uom);
  Future<Either<Failure, Uom>> updateUom(Uom uom);
  Future<Either<Failure, void>> deleteUom(String id);
}
