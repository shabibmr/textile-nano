import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/sales_order_model.dart';

@singleton
class SalesRemoteDataSource {
  final Dio _dio;

  SalesRemoteDataSource(this._dio);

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
}
