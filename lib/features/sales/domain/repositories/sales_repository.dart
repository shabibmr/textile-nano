import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sales_order.dart';
import '../entities/sales_invoice.dart';
import '../entities/delivery_note.dart';
import '../entities/credit_note.dart';

abstract class SalesRepository {
  // Sales Order methods
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders();
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id);
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order);
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order);
  Future<Either<Failure, void>> deleteSalesOrder(String id);

  // Sales Invoice methods
  Future<Either<Failure, List<SalesInvoice>>> getSalesInvoices();
  Future<Either<Failure, SalesInvoice>> getSalesInvoice(String id);
  Future<Either<Failure, SalesInvoice>> createSalesInvoice(
    SalesInvoice invoice,
  );
  Future<Either<Failure, SalesInvoice>> updateSalesInvoice(
    SalesInvoice invoice,
  );
  Future<Either<Failure, void>> deleteSalesInvoice(String id);
  Future<Either<Failure, void>> postSalesInvoice(String id);

  // Delivery Note methods
  Future<Either<Failure, List<DeliveryNote>>> getDeliveryNotes();
  Future<Either<Failure, DeliveryNote>> getDeliveryNote(String id);
  Future<Either<Failure, DeliveryNote>> createDeliveryNote(DeliveryNote note);
  Future<Either<Failure, DeliveryNote>> updateDeliveryNote(DeliveryNote note);
  Future<Either<Failure, void>> deleteDeliveryNote(String id);
  Future<Either<Failure, void>> postDeliveryNote(String id);

  // Credit Note methods
  Future<Either<Failure, List<CreditNote>>> getCreditNotes();
  Future<Either<Failure, CreditNote>> getCreditNote(String id);
  Future<Either<Failure, CreditNote>> createCreditNote(CreditNote note);
  Future<Either<Failure, CreditNote>> updateCreditNote(CreditNote note);
  Future<Either<Failure, void>> deleteCreditNote(String id);
  Future<Either<Failure, void>> postCreditNote(String id);
}
