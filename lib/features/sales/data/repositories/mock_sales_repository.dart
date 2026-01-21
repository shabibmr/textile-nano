import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/entities/delivery_note.dart';
import '../../domain/entities/credit_note.dart';
import '../../domain/repositories/sales_repository.dart';

class MockSalesRepository implements SalesRepository {
  final List<SalesOrder> _orders = [
    SalesOrder(
      id: '1',
      orderNumber: 'SO-001',
      orderDate: DateTime.now(),
      customer: const Contact(
        id: '1',
        name: 'John Doe',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesOrderStatus.pending,
    ),
    SalesOrder(
      id: '2',
      orderNumber: 'SO-002',
      orderDate: DateTime.now().subtract(const Duration(days: 1)),
      customer: const Contact(
        id: '2',
        name: 'Jane Smith',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesOrderStatus.completed,
    ),
  ];

  final List<SalesInvoice> _invoices = [
    SalesInvoice(
      id: '1',
      voucherNo: 'INV-001',
      voucherDate: DateTime.now(),
      customer: const Contact(
        id: '1',
        name: 'John Doe',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesInvoiceStatus.draft,
      totalAmount: 1000.0,
      subTotal: 1000.0,
      branchId: 1,
      fiscalYear: '2023-24',
      createdOn: DateTime.now(),
      createdBy: 1,
    ),
    SalesInvoice(
      id: '2',
      voucherNo: 'INV-002',
      voucherDate: DateTime.now().subtract(const Duration(days: 2)),
      customer: const Contact(
        id: '2',
        name: 'Jane Smith',
        type: ContactType.customer,
      ),
      items: const [],
      status: SalesInvoiceStatus.posted,
      totalAmount: 2500.0,
      subTotal: 2500.0,
      branchId: 1,
      fiscalYear: '2023-24',
      createdOn: DateTime.now().subtract(const Duration(days: 2)),
      createdBy: 1,
    ),
  ];

  final List<DeliveryNote> _deliveryNotes = [];
  final List<CreditNote> _creditNotes = [];

  // ======================================================================
  // SALES ORDER METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_orders);
  }

  @override
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final order = _orders.firstWhere((o) => o.id == id);
      return Right(order);
    } catch (e) {
      return Left(ServerFailure('Order not found'));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order) async {
    await Future.delayed(const Duration(seconds: 1));
    final newOrder = SalesOrder(
      id: const Uuid().v4(),
      orderNumber: order.orderNumber,
      orderDate: order.orderDate,
      customer: order.customer,
      items: order.items,
      status: order.status,
      remarks: order.remarks,
      discountTotal: order.discountTotal,
      taxTotal: order.taxTotal,
    );
    _orders.add(newOrder);
    return Right(newOrder);
  }

  @override
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _orders[index] = order;
      return Right(order);
    }
    return Left(ServerFailure('Order not found'));
  }

  @override
  Future<Either<Failure, void>> deleteSalesOrder(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _orders.removeWhere((o) => o.id == id);
    return const Right(null);
  }

  // ======================================================================
  // SALES INVOICE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<SalesInvoice>>> getSalesInvoices() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_invoices);
  }

  @override
  Future<Either<Failure, SalesInvoice>> getSalesInvoice(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final invoice = _invoices.firstWhere((inv) => inv.id == id);
      return Right(invoice);
    } catch (e) {
      return Left(ServerFailure('Invoice not found'));
    }
  }

  @override
  Future<Either<Failure, SalesInvoice>> createSalesInvoice(
    SalesInvoice invoice,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final newInvoice = invoice.copyWith(id: const Uuid().v4());
    _invoices.add(newInvoice);
    return Right(newInvoice);
  }

  @override
  Future<Either<Failure, SalesInvoice>> updateSalesInvoice(
    SalesInvoice invoice,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _invoices.indexWhere((inv) => inv.id == invoice.id);
    if (index != -1) {
      _invoices[index] = invoice;
      return Right(invoice);
    }
    return Left(ServerFailure('Invoice not found'));
  }

  @override
  Future<Either<Failure, void>> deleteSalesInvoice(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _invoices.removeWhere((inv) => inv.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> postSalesInvoice(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _invoices.indexWhere((inv) => inv.id == id);
    if (index != -1) {
      // Update status to posted
      _invoices[index] = _invoices[index].copyWith(
        status: SalesInvoiceStatus.posted,
      );
      return const Right(null);
    }
    return Left(ServerFailure('Invoice not found'));
  }

  // ======================================================================
  // DELIVERY NOTE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<DeliveryNote>>> getDeliveryNotes() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_deliveryNotes);
  }

  @override
  Future<Either<Failure, DeliveryNote>> getDeliveryNote(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final note = _deliveryNotes.firstWhere((n) => n.id == id);
      return Right(note);
    } catch (e) {
      return Left(ServerFailure('Delivery note not found'));
    }
  }

  @override
  Future<Either<Failure, DeliveryNote>> createDeliveryNote(
    DeliveryNote note,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final newNote = note.copyWith(id: const Uuid().v4());
    _deliveryNotes.add(newNote);
    return Right(newNote);
  }

  @override
  Future<Either<Failure, DeliveryNote>> updateDeliveryNote(
    DeliveryNote note,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _deliveryNotes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _deliveryNotes[index] = note;
      return Right(note);
    }
    return Left(ServerFailure('Delivery note not found'));
  }

  @override
  Future<Either<Failure, void>> deleteDeliveryNote(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _deliveryNotes.removeWhere((n) => n.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> postDeliveryNote(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _deliveryNotes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _deliveryNotes[index] = _deliveryNotes[index].copyWith(
        status: DeliveryNoteStatus.posted,
      );
      return const Right(null);
    }
    return Left(ServerFailure('Delivery note not found'));
  }

  // ======================================================================
  // CREDIT NOTE METHODS
  // ======================================================================

  @override
  Future<Either<Failure, List<CreditNote>>> getCreditNotes() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_creditNotes);
  }

  @override
  Future<Either<Failure, CreditNote>> getCreditNote(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final note = _creditNotes.firstWhere((n) => n.id == id);
      return Right(note);
    } catch (e) {
      return Left(ServerFailure('Credit note not found'));
    }
  }

  @override
  Future<Either<Failure, CreditNote>> createCreditNote(CreditNote note) async {
    await Future.delayed(const Duration(seconds: 1));
    final newNote = note.copyWith(id: const Uuid().v4());
    _creditNotes.add(newNote);
    return Right(newNote);
  }

  @override
  Future<Either<Failure, CreditNote>> updateCreditNote(CreditNote note) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _creditNotes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _creditNotes[index] = note;
      return Right(note);
    }
    return Left(ServerFailure('Credit note not found'));
  }

  @override
  Future<Either<Failure, void>> deleteCreditNote(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _creditNotes.removeWhere((n) => n.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> postCreditNote(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _creditNotes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _creditNotes[index] = _creditNotes[index].copyWith(
        status: CreditNoteStatus.posted,
      );
      return const Right(null);
    }
    return Left(ServerFailure('Credit note not found'));
  }
}
