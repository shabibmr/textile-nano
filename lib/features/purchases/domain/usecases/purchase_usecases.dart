import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/purchase_order.dart';
import '../repositories/purchase_repository.dart';

class GetPurchaseOrders {
  final PurchaseRepository repository;
  GetPurchaseOrders(this.repository);
  Future<Either<Failure, List<PurchaseOrder>>> call() =>
      repository.getPurchaseOrders();
}

class CreatePurchaseOrder {
  final PurchaseRepository repository;
  CreatePurchaseOrder(this.repository);
  Future<Either<Failure, PurchaseOrder>> call(PurchaseOrder order) =>
      repository.createPurchaseOrder(order);
}

class UpdatePurchaseOrder {
  final PurchaseRepository repository;
  UpdatePurchaseOrder(this.repository);
  Future<Either<Failure, PurchaseOrder>> call(PurchaseOrder order) =>
      repository.updatePurchaseOrder(order);
}

class DeletePurchaseOrder {
  final PurchaseRepository repository;
  DeletePurchaseOrder(this.repository);
  Future<Either<Failure, void>> call(String id) =>
      repository.deletePurchaseOrder(id);
}
