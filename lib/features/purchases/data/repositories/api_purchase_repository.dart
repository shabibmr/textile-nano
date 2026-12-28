import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../contacts/domain/entities/contact.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/repositories/purchase_repository.dart';

class ApiPurchaseRepository implements PurchaseRepository {
  final Dio _dio;

  ApiPurchaseRepository(this._dio);

  @override
  Future<Either<Failure, List<PurchaseOrder>>> getPurchaseOrders() async {
    try {
      final orders = <PurchaseOrder>[];
      // The server answers one page at a time.
      for (var page = 1, pages = 1; page <= pages; page++) {
        final response = await _dio.get(
          '/transactions/purchase-orders',
          queryParameters: {'page': page, 'limit': 500},
        );
        final body = response.data;
        orders.addAll(_rows(body).map(_order));
        pages = body is Map ? body['totalPages'] as int? ?? 1 : 1;
      }
      return Right(orders);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, PurchaseOrder>> createPurchaseOrder(PurchaseOrder order) async {
    try {
      final branchId = await _firstBranchId();
      final response = await _dio.post('/transactions/purchase-orders', data: {
        'voucherNo': order.poNumber,
        'voucherDate': order.orderDate.toIso8601String().substring(0, 10),
        'branchId': branchId,
        'contactId': int.parse(order.supplier.id),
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
              'rate': line.unitCost,
              'grossAmount': line.quantity * line.unitCost,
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
  Future<Either<Failure, PurchaseOrder>> updatePurchaseOrder(PurchaseOrder order) async {
    try {
      final response = await _dio.put('/transactions/purchase-orders/${order.id}', data: {
        'narration': order.remarks,
        'totalAmount': order.totalAmount,
      });
      return Right(_order(Map<String, dynamic>.from(response.data as Map)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePurchaseOrder(String id) async {
    try {
      await _dio.delete('/transactions/purchase-orders/$id');
      return const Right(null);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  List<Map<String, dynamic>> _rows(dynamic data) {
    if (data is Map && data['data'] is List) {
      return (data['data'] as List).map((row) => Map<String, dynamic>.from(row)).toList();
    }
    return const [];
  }

  /// The year the server marks as active, as tailor work orders use.
  Future<String> _fiscalYear() async {
    final response = await _dio.get(
      '/fiscal-years/active',
      options: Options(validateStatus: (status) => status == 200 || status == 404),
    );
    if (response.statusCode == 404) {
      throw StateError('Set an active fiscal year before posting a purchase order.');
    }
    return response.data['yearName'] as String;
  }

  Future<int> _firstBranchId() async {
    final response = await _dio.get('/branches');
    final rows = response.data as List;
    if (rows.isEmpty) {
      throw StateError('Create a branch before posting a purchase order.');
    }
    return rows.first['branchId'] as int;
  }

  PurchaseOrder _order(Map<String, dynamic> json) {
    final contact = json['contact'];
    final name = contact is Map ? '${contact['contactName'] ?? contact['contact_name'] ?? 'Supplier'}' : 'Supplier';
    final id = contact is Map ? '${contact['contactId'] ?? contact['contact_id'] ?? 0}' : '0';
    final statusName = '${json['status'] ?? 'Draft'}'.toLowerCase();
    return PurchaseOrder(
      id: '${json['id']}',
      poNumber: '${json['voucherNo'] ?? json['voucher_no'] ?? ''}',
      supplier: Contact(id: id, name: name, type: ContactType.supplier),
      orderDate: DateTime.tryParse('${json['voucherDate'] ?? json['voucher_date']}') ?? DateTime.now(),
      items: const [],
      status: statusName == 'cancelled'
          ? PurchaseOrderStatus.cancelled
          : statusName == 'completed'
              ? PurchaseOrderStatus.received
              : PurchaseOrderStatus.draft,
      taxTotal: double.tryParse('${json['taxTotal'] ?? json['tax_total'] ?? 0}') ?? 0,
      remarks: json['narration'] as String?,
      savedTotal: double.tryParse('${json['totalAmount'] ?? 0}') ?? 0,
    );
  }
}
