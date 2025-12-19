import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/purchase_order.dart';

abstract class PurchaseRepository {
  Future<Either<Failure, List<PurchaseOrder>>> getPurchaseOrders();
  Future<Either<Failure, PurchaseOrder>> createPurchaseOrder(
    PurchaseOrder order,
  );
  Future<Either<Failure, PurchaseOrder>> updatePurchaseOrder(
    PurchaseOrder order,
  );
  Future<Either<Failure, void>> deletePurchaseOrder(String id);
}
