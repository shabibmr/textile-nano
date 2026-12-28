import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../domain/entities/credit_note.dart';
import '../../domain/entities/delivery_note.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/sales_repository.dart';

class ApiSalesRepository implements SalesRepository {
  final Dio _dio;

  ApiSalesRepository(this._dio);

  @override
  Future<Either<Failure, List<SalesOrder>>> getSalesOrders() async {
    try {
      final orders = <SalesOrder>[];
      // The server answers one page at a time.
      for (var page = 1, pages = 1; page <= pages; page++) {
        final response = await _dio.get(
          '/transactions/sales-orders',
          queryParameters: {'page': page, 'limit': 500},
        );
        final body = response.data;
        if (body is! Map) break;
        for (final row in body['data'] as List? ?? const []) {
          orders.add(_order(Map<String, dynamic>.from(row as Map)));
        }
        pages = body['totalPages'] as int? ?? 1;
      }
      return Right(orders);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> getSalesOrder(String id) =>
      _one('/transactions/sales-orders/$id', _order);

  @override
  Future<Either<Failure, SalesOrder>> createSalesOrder(SalesOrder order) async {
    try {
      final branchId = await _branchId();
      final response = await _dio.post('/transactions/sales-orders', data: {
        'voucherNo': order.orderNumber,
        'voucherDate': _date(order.orderDate),
        'branchId': branchId,
        'contactId': int.parse(order.customer.id),
        'fiscalYear': await _fiscalYear(),
        'totalAmount': order.totalAmount,
        'narration': order.remarks,
        'status': 'Draft',
        'lineItems': [
          for (final line in order.items)
            {
              'itemId': line.product.id,
              'uomId': line.product.defaultUom?.id,
              'quantity': line.quantity,
              'rate': line.unitPrice,
              'grossAmount': line.quantity * line.unitPrice,
              'discountAmount': line.discountAmount,
              'taxAmount': line.taxAmount,
              'netAmount': line.subtotal,
            },
        ],
      });
      return Right(_order(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, SalesOrder>> updateSalesOrder(SalesOrder order) =>
      _put('/transactions/sales-orders/${order.id}', {'narration': order.remarks, 'totalAmount': order.totalAmount}, _order);

  @override
  Future<Either<Failure, void>> deleteSalesOrder(String id) =>
      _delete('/transactions/sales-orders/$id');

  @override
  Future<Either<Failure, List<SalesInvoice>>> getSalesInvoices() =>
      _list('/transactions/sales-vouchers', _invoice);

  @override
  Future<Either<Failure, SalesInvoice>> getSalesInvoice(String id) =>
      _one('/transactions/sales-vouchers/$id', _invoice);

  @override
  Future<Either<Failure, SalesInvoice>> createSalesInvoice(SalesInvoice invoice) async {
    try {
      final branchId = await _branchId();
      final response = await _dio.post('/transactions/sales-vouchers', data: {
        'voucherNo': invoice.voucherNo,
        'voucherDate': _date(invoice.voucherDate),
        'branchId': branchId,
        'contactId': int.parse(invoice.customer.id),
        'godownId': invoice.defaultGodown?.id,
        'fiscalYear': await _fiscalYear(),
        'totalAmount': invoice.totalAmount,
        'subTotal': invoice.subTotal,
        'taxTotal': invoice.taxTotal,
        'discountTotal': invoice.discountTotal,
        'narration': invoice.narration,
        'status': 'Draft',
        'lineItems': [
          for (final line in invoice.items)
            {
              'itemId': line.item.id,
              'uomId': line.uom.id,
              'godownId': line.godown.id,
              'quantity': line.quantity,
              'rate': line.rate,
              'grossAmount': line.grossAmount,
              'discountPercent': line.discountPercent,
              'discountAmount': line.discountAmount,
              'taxPercent': line.taxPercent,
              'taxAmount': line.taxAmount,
              'netAmount': line.netAmount,
            },
        ],
      });
      return Right(_invoice(Map<String, dynamic>.from(response.data as Map)));
    } on DioException catch (error) {
      return Left(ServerFailure(_dioMessage(error)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, SalesInvoice>> updateSalesInvoice(SalesInvoice invoice) =>
      _put('/transactions/sales-vouchers/${invoice.id}', {'narration': invoice.narration, 'totalAmount': invoice.totalAmount}, _invoice);

  @override
  Future<Either<Failure, void>> deleteSalesInvoice(String id) =>
      _delete('/transactions/sales-vouchers/$id');

  @override
  Future<Either<Failure, void>> postSalesInvoice(String id) async {
    final result = await _put('/transactions/sales-vouchers/$id', {'status': 'Approved'}, (json) => json);
    return result.fold((failure) => Left(failure), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, List<DeliveryNote>>> getDeliveryNotes() =>
      _list('/transactions/delivery-notes', _delivery);

  @override
  Future<Either<Failure, DeliveryNote>> getDeliveryNote(String id) =>
      _one('/transactions/delivery-notes/$id', _delivery);

  @override
  Future<Either<Failure, DeliveryNote>> createDeliveryNote(DeliveryNote note) async {
    try {
      final response = await _dio.post('/transactions/delivery-notes', data: {
        'voucherNo': note.voucherNo,
        'voucherDate': _date(note.voucherDate),
        'branchId': note.branchId,
        'fiscalYear': note.fiscalYear,
        'totalAmount': note.totalAmount,
        'subTotal': note.subTotal,
        'narration': note.narration,
        'status': 'Draft',
      });
      return Right(_delivery(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, DeliveryNote>> updateDeliveryNote(DeliveryNote note) =>
      _put('/transactions/delivery-notes/${note.id}', {'narration': note.narration}, _delivery);

  @override
  Future<Either<Failure, void>> deleteDeliveryNote(String id) =>
      _delete('/transactions/delivery-notes/$id');

  @override
  Future<Either<Failure, void>> postDeliveryNote(String id) async {
    final result = await _put('/transactions/delivery-notes/$id', {'status': 'Approved'}, (json) => json);
    return result.fold((failure) => Left(failure), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, List<CreditNote>>> getCreditNotes() =>
      _list('/transactions/credit-notes', _credit);

  @override
  Future<Either<Failure, CreditNote>> getCreditNote(String id) =>
      _one('/transactions/credit-notes/$id', _credit);

  @override
  Future<Either<Failure, CreditNote>> createCreditNote(CreditNote note) async {
    try {
      final response = await _dio.post('/transactions/credit-notes', data: {
        'voucherNo': note.voucherNo,
        'voucherDate': _date(note.voucherDate),
        'branchId': note.branchId,
        'fiscalYear': note.fiscalYear,
        'totalAmount': note.totalAmount,
        'subTotal': note.subTotal,
        'narration': note.narration,
        'status': 'Draft',
      });
      return Right(_credit(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, CreditNote>> updateCreditNote(CreditNote note) =>
      _put('/transactions/credit-notes/${note.id}', {'narration': note.narration}, _credit);

  @override
  Future<Either<Failure, void>> deleteCreditNote(String id) =>
      _delete('/transactions/credit-notes/$id');

  @override
  Future<Either<Failure, void>> postCreditNote(String id) async {
    final result = await _put('/transactions/credit-notes/$id', {'status': 'Approved'}, (json) => json);
    return result.fold((failure) => Left(failure), (_) => const Right(null));
  }

  Future<Either<Failure, List<T>>> _list<T>(String path, T Function(Map<String, dynamic>) map) async {
    try {
      final response = await _dio.get(path);
      final body = response.data;
      final rows = body is Map && body['data'] is List ? body['data'] as List : const [];
      return Right(rows.map((row) => map(Map<String, dynamic>.from(row))).toList());
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, T>> _one<T>(String path, T Function(Map<String, dynamic>) map) async {
    try {
      final response = await _dio.get(path);
      return Right(map(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, T>> _put<T>(String path, Map<String, dynamic> body, T Function(Map<String, dynamic>) map) async {
    try {
      final response = await _dio.put(path, data: body);
      return Right(map(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, void>> _delete(String path) async {
    try {
      await _dio.delete(path);
      return const Right(null);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  /// The year the server marks as active, as tailor work orders use.
  Future<String> _fiscalYear() async {
    final response = await _dio.get(
      '/fiscal-years/active',
      options: Options(validateStatus: (status) => status == 200 || status == 404),
    );
    if (response.statusCode == 404) {
      throw StateError('Set an active fiscal year before posting a sale.');
    }
    return response.data['yearName'] as String;
  }

  Future<int> _branchId() async {
    final response = await _dio.get('/branches');
    final rows = response.data as List;
    if (rows.isEmpty) throw StateError('Create a branch before posting a sales order.');
    return rows.first['branchId'] as int;
  }

  String _date(DateTime value) => value.toIso8601String().substring(0, 10);

  Contact _customer(Map<String, dynamic> json) {
    final contact = json['contact'];
    if (contact is Map) {
      return Contact(
        id: '${contact['contactId'] ?? contact['contact_id'] ?? 0}',
        name: '${contact['contactName'] ?? contact['contact_name'] ?? 'Customer'}',
        type: ContactType.customer,
      );
    }
    return const Contact(id: '0', name: 'Customer', type: ContactType.customer);
  }

  SalesOrderStatus _orderStatus(String status) {
    switch (status.toLowerCase()) {
      case 'cancelled':
        return SalesOrderStatus.cancelled;
      case 'completed':
        return SalesOrderStatus.completed;
      case 'approved':
        return SalesOrderStatus.pending;
      default:
        return SalesOrderStatus.draft;
    }
  }

  SalesOrder _order(Map<String, dynamic> json) {
    return SalesOrder(
      id: '${json['id']}',
      orderNumber: '${json['voucherNo'] ?? ''}',
      customer: _customer(json),
      orderDate: DateTime.tryParse('${json['voucherDate']}') ?? DateTime.now(),
      items: const [],
      status: _orderStatus('${json['status'] ?? 'Draft'}'),
      taxTotal: double.tryParse('${json['taxTotal'] ?? 0}') ?? 0,
      discountTotal: double.tryParse('${json['discountTotal'] ?? 0}') ?? 0,
      savedTotal: double.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
      remarks: json['narration'] as String?,
    );
  }

  SalesInvoice _invoice(Map<String, dynamic> json) {
    final status = '${json['status'] ?? 'Draft'}'.toLowerCase();
    return SalesInvoice(
      id: '${json['id']}',
      voucherNo: '${json['voucherNo'] ?? ''}',
      voucherDate: DateTime.tryParse('${json['voucherDate']}') ?? DateTime.now(),
      customer: _customer(json),
      items: const [],
      status: status == 'cancelled'
          ? SalesInvoiceStatus.cancelled
          : status == 'approved' || status == 'completed'
              ? SalesInvoiceStatus.posted
              : SalesInvoiceStatus.draft,
      isCancelled: json['isCancelled'] == true,
      totalAmount: double.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
      subTotal: double.tryParse('${json['subTotal'] ?? 0}') ?? 0,
      taxTotal: double.tryParse('${json['taxTotal'] ?? 0}') ?? 0,
      discountTotal: double.tryParse('${json['discountTotal'] ?? 0}') ?? 0,
      branchId: json['branchId'] as int? ?? 0,
      fiscalYear: '${json['fiscalYear'] ?? ''}',
      createdOn: DateTime.tryParse('${json['createdOn']}') ?? DateTime.now(),
      createdBy: json['createdBy'] as int? ?? 0,
      narration: json['narration'] as String?,
    );
  }

  DeliveryNote _delivery(Map<String, dynamic> json) {
    return DeliveryNote(
      id: '${json['id']}',
      voucherNo: '${json['voucherNo'] ?? ''}',
      voucherDate: DateTime.tryParse('${json['voucherDate']}') ?? DateTime.now(),
      customer: _customer(json),
      items: const [],
      totalAmount: double.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
      subTotal: double.tryParse('${json['subTotal'] ?? 0}') ?? 0,
      branchId: json['branchId'] as int? ?? 0,
      fiscalYear: '${json['fiscalYear'] ?? ''}',
      createdOn: DateTime.tryParse('${json['createdOn']}') ?? DateTime.now(),
      createdBy: json['createdBy'] as int? ?? 0,
      narration: json['narration'] as String?,
    );
  }

  CreditNote _credit(Map<String, dynamic> json) {
    return CreditNote(
      id: '${json['id']}',
      voucherNo: '${json['voucherNo'] ?? ''}',
      voucherDate: DateTime.tryParse('${json['voucherDate']}') ?? DateTime.now(),
      customer: _customer(json),
      items: const [],
      totalAmount: double.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
      subTotal: double.tryParse('${json['subTotal'] ?? 0}') ?? 0,
      branchId: json['branchId'] as int? ?? 0,
      fiscalYear: '${json['fiscalYear'] ?? ''}',
      createdOn: DateTime.tryParse('${json['createdOn']}') ?? DateTime.now(),
      createdBy: json['createdBy'] as int? ?? 0,
      narration: json['narration'] as String?,
    );
  }

  String _dioMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    return 'Could not reach the server.';
  }
}
