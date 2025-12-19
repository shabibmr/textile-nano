import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sales_order.dart';

abstract class SalesRepository {
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders();
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id);
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order);
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order);
  Future<Either<Failure, void>> deleteSalesOrder(String id);
}
