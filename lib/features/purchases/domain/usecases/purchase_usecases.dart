import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/purchase_order.dart';
import '../repositories/purchase_repository.dart';

@injectable
class GetPurchaseOrders {
  final PurchaseRepository repository;
  GetPurchaseOrders(this.repository);
  Future<Either<Failure, List<PurchaseOrder>>> call() =>
      repository.getPurchaseOrders();
}

@injectable
class CreatePurchaseOrder {
  final PurchaseRepository repository;
  CreatePurchaseOrder(this.repository);
  Future<Either<Failure, PurchaseOrder>> call(PurchaseOrder order) =>
      repository.createPurchaseOrder(order);
}

@injectable
class UpdatePurchaseOrder {
  final PurchaseRepository repository;
  UpdatePurchaseOrder(this.repository);
  Future<Either<Failure, PurchaseOrder>> call(PurchaseOrder order) =>
      repository.updatePurchaseOrder(order);
}

@injectable
class DeletePurchaseOrder {
  final PurchaseRepository repository;
  DeletePurchaseOrder(this.repository);
  Future<Either<Failure, void>> call(String id) =>
      repository.deletePurchaseOrder(id);
}
