import 'package:dio/dio.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/sales_order_model.dart';
import '../models/sales_invoice_model.dart';

class SalesRemoteDataSource {
  final Dio _dio;

  SalesRemoteDataSource(this._dio);

  // ======================================================================
  // SALES ORDER METHODS
  // ======================================================================

  Future<List<SalesOrderModel>> getSalesOrders() async {
    try {
      final response = await _dio.get(ApiConstants.salesOrdersEndpoint);
      return (response.data as List)
          .map((json) => SalesOrderModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch sales orders');
    }
  }

  Future<SalesOrderModel> createSalesOrder(SalesOrderModel order) async {
    try {
      final response = await _dio.post(
        ApiConstants.salesOrdersEndpoint,
        data: order.toJson(),
      );
      return SalesOrderModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create sales order');
    }
  }

  Future<SalesOrderModel> updateSalesOrder(SalesOrderModel order) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.salesOrdersEndpoint}/${order.id}',
        data: order.toJson(),
      );
      return SalesOrderModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update sales order');
    }
  }

  Future<void> deleteSalesOrder(String id) async {
    try {
      await _dio.delete('${ApiConstants.salesOrdersEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete sales order');
    }
  }

  // ======================================================================
  // SALES INVOICE METHODS
  // ======================================================================

  Future<List<SalesInvoiceModel>> getSalesInvoices() async {
    try {
      final response = await _dio.get(
        '/api/vouchers',
        queryParameters: {'type': 'SALES_INVOICE'},
      );
      return (response.data as List)
          .map((json) => SalesInvoiceModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch sales invoices');
    }
  }

  Future<SalesInvoiceModel> getSalesInvoice(String id) async {
    try {
      final response = await _dio.get('/api/vouchers/$id');
      return SalesInvoiceModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to fetch sales invoice');
    }
  }

  Future<SalesInvoiceModel> createSalesInvoice(
    SalesInvoiceModel invoice,
  ) async {
    try {
      final response = await _dio.post(
        '/api/vouchers',
        data: {...invoice.toJson(), 'type': 'SALES_INVOICE'},
      );
      return SalesInvoiceModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create sales invoice');
    }
  }

  Future<SalesInvoiceModel> updateSalesInvoice(
    SalesInvoiceModel invoice,
  ) async {
    try {
      final response = await _dio.put(
        '/api/vouchers/${invoice.id}',
        data: invoice.toJson(),
      );
      return SalesInvoiceModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update sales invoice');
    }
  }

  Future<void> deleteSalesInvoice(String id) async {
    try {
      await _dio.delete('/api/vouchers/$id');
    } catch (e) {
      throw ServerException('Failed to delete sales invoice');
    }
  }

  Future<void> postSalesInvoice(String id) async {
    try {
      await _dio.post('/api/vouchers/$id/post');
    } catch (e) {
      throw ServerException('Failed to post sales invoice');
    }
  }
}
