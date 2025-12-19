import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/purchase_order_model.dart';

@singleton
class PurchaseRemoteDataSource {
  final Dio _dio;

  PurchaseRemoteDataSource(this._dio);

  Future<List<PurchaseOrderModel>> getPurchaseOrders() async {
    try {
      final response = await _dio.get(ApiConstants.purchasesEndpoint);
      return (response.data as List)
          .map((json) => PurchaseOrderModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch purchase orders');
    }
  }

  Future<PurchaseOrderModel> createPurchaseOrder(
    PurchaseOrderModel order,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.purchasesEndpoint,
        data: order.toJson(),
      );
      return PurchaseOrderModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create purchase order');
    }
  }

  Future<PurchaseOrderModel> updatePurchaseOrder(
    PurchaseOrderModel order,
  ) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.purchasesEndpoint}/${order.id}',
        data: order.toJson(),
      );
      return PurchaseOrderModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update purchase order');
    }
  }

  Future<void> deletePurchaseOrder(String id) async {
    try {
      await _dio.delete('${ApiConstants.purchasesEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete purchase order');
    }
  }
}
