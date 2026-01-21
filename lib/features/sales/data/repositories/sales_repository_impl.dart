import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/entities/delivery_note.dart';
import '../../domain/entities/credit_note.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_data_source.dart';
import '../models/sales_order_model.dart';
import '../models/sales_invoice_model.dart';

class SalesRepositoryImpl implements SalesRepository {
  final SalesRemoteDataSource remoteDataSource;

  SalesRepositoryImpl(this.remoteDataSource);

  // ======================================================================
  // SALES ORDER METHODS
  // ======================================================================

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

  // ======================================================================
  // SALES INVOICE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<SalesInvoice>>> getSalesInvoices() async {
    try {
      final models = await remoteDataSource.getSalesInvoices();
      // TODO: Add proper toEntity() conversion once model is complete
      return Right(models.map((m) => _modelToEntity(m)).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, SalesInvoice>> getSalesInvoice(String id) async {
    try {
      final model = await remoteDataSource.getSalesInvoice(id);
      return Right(_modelToEntity(model));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Sales invoice not found'));
    }
  }

  @override
  Future<Either<Failure, SalesInvoice>> createSalesInvoice(
    SalesInvoice invoice,
  ) async {
    try {
      final model = _entityToModel(invoice);
      final resultModel = await remoteDataSource.createSalesInvoice(model);
      return Right(_modelToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, SalesInvoice>> updateSalesInvoice(
    SalesInvoice invoice,
  ) async {
    try {
      final model = _entityToModel(invoice);
      final resultModel = await remoteDataSource.updateSalesInvoice(model);
      return Right(_modelToEntity(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSalesInvoice(String id) async {
    try {
      await remoteDataSource.deleteSalesInvoice(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> postSalesInvoice(String id) async {
    try {
      await remoteDataSource.postSalesInvoice(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to post invoice'));
    }
  }

  // ======================================================================
  // DELIVERY NOTE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<DeliveryNote>>> getDeliveryNotes() async {
    try {
      // TODO: Implement when data source is ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, DeliveryNote>> getDeliveryNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Delivery note not found'));
    }
  }

  @override
  Future<Either<Failure, DeliveryNote>> createDeliveryNote(
    DeliveryNote note,
  ) async {
    try {
      // TODO: Implement when data source and models are ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, DeliveryNote>> updateDeliveryNote(
    DeliveryNote note,
  ) async {
    try {
      // TODO: Implement when data source and models are ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDeliveryNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> postDeliveryNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to post delivery note'));
    }
  }

  // ======================================================================
  // CREDIT NOTE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<CreditNote>>> getCreditNotes() async {
    try {
      // TODO: Implement when data source is ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, CreditNote>> getCreditNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Credit note not found'));
    }
  }

  @override
  Future<Either<Failure, CreditNote>> createCreditNote(CreditNote note) async {
    try {
      // TODO: Implement when data source and models are ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, CreditNote>> updateCreditNote(CreditNote note) async {
    try {
      // TODO: Implement when data source and models are ready
      return Left(ServerFailure('Not implemented yet'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCreditNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> postCreditNote(String id) async {
    try {
      // TODO: Implement when data source is ready
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to post credit note'));
    }
  }

  // Helper methods for entity-model conversion
  // Note: This is a temporary solution. Ideally, these should be in the model class

  SalesInvoice _modelToEntity(SalesInvoiceModel model) {
    return SalesInvoice(
      id: model.id,
      voucherNo: model.voucherNo,
      voucherDate: model.voucherDate,
      customer: model.customer.toEntity(),
      ledger: model.ledger?.toEntity(),
      items: model.items
          .map(
            (item) => SalesInvoiceItem(
              id: item.id,
              item: _convertItem(item.item),
              quantity: item.quantity,
              rate: item.rate,
              grossAmount: item.grossAmount,
              discountPercent: item.discountPercent,
              discountAmount: item.discountAmount,
              taxPercent: item.taxPercent,
              taxAmount: item.taxAmount,
              netAmount: item.netAmount,
              godown: _convertGodown(item.godown),
              batchNo: item.batchNo,
              uom: _convertUom(item.uom),
              description: item.description,
            ),
          )
          .toList(),
      status: _stringToStatus(model.status),
      isCancelled: model.isCancelled,
      totalAmount: model.totalAmount,
      subTotal: model.subTotal,
      taxTotal: model.taxTotal,
      discountTotal: model.discountTotal,
      roundOff: model.roundOff,
      referenceNo: model.referenceNo,
      narration: model.narration,
      branchId: model.branchId,
      fiscalYear: model.fiscalYear,
      defaultGodown: model.defaultGodown != null
          ? _convertGodown(model.defaultGodown!)
          : null,
      currencyId: model.currencyId,
      exchangeRate: model.exchangeRate,
      createdOn: model.createdOn,
      createdBy: model.createdBy,
      modifiedOn: model.modifiedOn,
      modifiedBy: model.modifiedBy,
    );
  }

  SalesInvoiceModel _entityToModel(SalesInvoice entity) {
    // Note: This requires proper data model instances
    // For now, this is a placeholder that needs proper implementation
    throw UnimplementedError(
      'Entity to model conversion requires proper data models',
    );
  }

  // Temporary converters - ideally these should use proper mappers
  dynamic _convertItem(dynamic item) => item; // Placeholder
  dynamic _convertGodown(dynamic godown) => godown; // Placeholder
  dynamic _convertUom(dynamic uom) => uom; // Placeholder

  SalesInvoiceStatus _stringToStatus(String status) {
    switch (status.toLowerCase()) {
      case 'posted':
        return SalesInvoiceStatus.posted;
      case 'cancelled':
        return SalesInvoiceStatus.cancelled;
      default:
        return SalesInvoiceStatus.draft;
    }
  }
}
