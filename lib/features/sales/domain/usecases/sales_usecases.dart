import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sales_order.dart';
import '../repositories/sales_repository.dart';

class GetSalesOrders {
  final SalesRepository repository;
  GetSalesOrders(this.repository);

  Future<Either<Failure, List<SalesOrder>>> call() async {
    return await repository.getSalesOrders();
  }
}

class GetSalesOrder {
  final SalesRepository repository;
  GetSalesOrder(this.repository);

  Future<Either<Failure, SalesOrder>> call(String id) async {
    return await repository.getSalesOrder(id);
  }
}

class CreateSalesOrder {
  final SalesRepository repository;
  CreateSalesOrder(this.repository);

  Future<Either<Failure, SalesOrder>> call(SalesOrder order) async {
    return await repository.createSalesOrder(order);
  }
}

class UpdateSalesOrder {
  final SalesRepository repository;
  UpdateSalesOrder(this.repository);

  Future<Either<Failure, SalesOrder>> call(SalesOrder order) async {
    return await repository.updateSalesOrder(order);
  }
}

class DeleteSalesOrder {
  final SalesRepository repository;
  DeleteSalesOrder(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteSalesOrder(id);
  }
}
