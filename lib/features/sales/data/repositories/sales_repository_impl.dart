import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_data_source.dart';
import '../models/sales_order_model.dart';

@Singleton(as: SalesRepository)
class SalesRepositoryImpl implements SalesRepository {
  final SalesRemoteDataSource remoteDataSource;

  SalesRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() async {
    try {
      final models = await remoteDataSource.getSalesOrders();
      return Right(models.map((m) => m.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id) async {
    try {
      final orders = await remoteDataSource.getSalesOrders();
      final order = orders.firstWhere((o) => o.id == id);
      return Right(order.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Sales order not found'));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order) async {
    try {
      final model = SalesOrderModel.fromEntity(order);
      final resultModel = await remoteDataSource.createSalesOrder(model);
      return Right(resultModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order) async {
    try {
      final model = SalesOrderModel.fromEntity(order);
      final resultModel = await remoteDataSource.updateSalesOrder(model);
      return Right(resultModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSalesOrder(String id) async {
    try {
      await remoteDataSource.deleteSalesOrder(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }
}
