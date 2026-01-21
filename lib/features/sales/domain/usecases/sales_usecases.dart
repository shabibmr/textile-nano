import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sales_order.dart';
import '../entities/sales_invoice.dart';
import '../entities/delivery_note.dart';
import '../entities/credit_note.dart';
import '../repositories/sales_repository.dart';

// ============================================================================
// SALES ORDER USE CASES
// ============================================================================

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

// ============================================================================
// SALES INVOICE USE CASES
// ============================================================================

class GetSalesInvoices {
  final SalesRepository repository;
  GetSalesInvoices(this.repository);

  Future<Either<Failure, List<SalesInvoice>>> call() async {
    return await repository.getSalesInvoices();
  }
}

class GetSalesInvoice {
  final SalesRepository repository;
  GetSalesInvoice(this.repository);

  Future<Either<Failure, SalesInvoice>> call(String id) async {
    return await repository.getSalesInvoice(id);
  }
}

class CreateSalesInvoice {
  final SalesRepository repository;
  CreateSalesInvoice(this.repository);

  Future<Either<Failure, SalesInvoice>> call(SalesInvoice invoice) async {
    return await repository.createSalesInvoice(invoice);
  }
}

class UpdateSalesInvoice {
  final SalesRepository repository;
  UpdateSalesInvoice(this.repository);

  Future<Either<Failure, SalesInvoice>> call(SalesInvoice invoice) async {
    return await repository.updateSalesInvoice(invoice);
  }
}

class DeleteSalesInvoice {
  final SalesRepository repository;
  DeleteSalesInvoice(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteSalesInvoice(id);
  }
}

class PostSalesInvoice {
  final SalesRepository repository;
  PostSalesInvoice(this.repository);

  /// Posts a sales invoice, changing status from Draft to Posted
  /// This triggers stock updates on the backend
  Future<Either<Failure, void>> call(String id) async {
    return await repository.postSalesInvoice(id);
  }
}

// ============================================================================
// DELIVERY NOTE USE CASES
// ============================================================================

class GetDeliveryNotes {
  final SalesRepository repository;
  GetDeliveryNotes(this.repository);

  Future<Either<Failure, List<DeliveryNote>>> call() async {
    return await repository.getDeliveryNotes();
  }
}

class GetDeliveryNote {
  final SalesRepository repository;
  GetDeliveryNote(this.repository);

  Future<Either<Failure, DeliveryNote>> call(String id) async {
    return await repository.getDeliveryNote(id);
  }
}

class CreateDeliveryNote {
  final SalesRepository repository;
  CreateDeliveryNote(this.repository);

  Future<Either<Failure, DeliveryNote>> call(DeliveryNote note) async {
    return await repository.createDeliveryNote(note);
  }
}

class UpdateDeliveryNote {
  final SalesRepository repository;
  UpdateDeliveryNote(this.repository);

  Future<Either<Failure, DeliveryNote>> call(DeliveryNote note) async {
    return await repository.updateDeliveryNote(note);
  }
}

class DeleteDeliveryNote {
  final SalesRepository repository;
  DeleteDeliveryNote(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteDeliveryNote(id);
  }
}

class PostDeliveryNote {
  final SalesRepository repository;
  PostDeliveryNote(this.repository);

  /// Posts a delivery note, changing status from Draft to Posted
  /// This triggers stock updates on the backend
  Future<Either<Failure, void>> call(String id) async {
    return await repository.postDeliveryNote(id);
  }
}

// ============================================================================
// CREDIT NOTE USE CASES
// ============================================================================

class GetCreditNotes {
  final SalesRepository repository;
  GetCreditNotes(this.repository);

  Future<Either<Failure, List<CreditNote>>> call() async {
    return await repository.getCreditNotes();
  }
}

class GetCreditNote {
  final SalesRepository repository;
  GetCreditNote(this.repository);

  Future<Either<Failure, CreditNote>> call(String id) async {
    return await repository.getCreditNote(id);
  }
}

class CreateCreditNote {
  final SalesRepository repository;
  CreateCreditNote(this.repository);

  Future<Either<Failure, CreditNote>> call(CreditNote note) async {
    return await repository.createCreditNote(note);
  }
}

class UpdateCreditNote {
  final SalesRepository repository;
  UpdateCreditNote(this.repository);

  Future<Either<Failure, CreditNote>> call(CreditNote note) async {
    return await repository.updateCreditNote(note);
  }
}

class DeleteCreditNote {
  final SalesRepository repository;
  DeleteCreditNote(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteCreditNote(id);
  }
}

class PostCreditNote {
  final SalesRepository repository;
  PostCreditNote(this.repository);

  /// Posts a credit note, changing status from Draft to Posted
  /// This triggers stock updates on the backend (increases stock for sales returns)
  Future<Either<Failure, void>> call(String id) async {
    return await repository.postCreditNote(id);
  }
}
