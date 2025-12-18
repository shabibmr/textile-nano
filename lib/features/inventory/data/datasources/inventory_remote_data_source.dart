import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';
import '../models/uom_model.dart';

@singleton
class InventoryRemoteDataSource {
  final Dio _dio;

  InventoryRemoteDataSource(this._dio);

  // Products
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get(ApiConstants.productsEndpoint);
      return (response.data as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch products');
    }
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    try {
      final response = await _dio.post(
        ApiConstants.productsEndpoint,
        data: product.toJson(),
      );
      return ProductModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create product');
    }
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.productsEndpoint}/${product.id}',
        data: product.toJson(),
      );
      return ProductModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update product');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _dio.delete('${ApiConstants.productsEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete product');
    }
  }

  // UOMs
  Future<List<UomModel>> getUoms() async {
    try {
      final response = await _dio.get(ApiConstants.uomEndpoint);
      return (response.data as List)
          .map((json) => UomModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch UOMs');
    }
  }

  Future<UomModel> createUom(UomModel uom) async {
    try {
      final response = await _dio.post(
        ApiConstants.uomEndpoint,
        data: uom.toJson(),
      );
      return UomModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create UOM');
    }
  }

  Future<UomModel> updateUom(UomModel uom) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.uomEndpoint}/${uom.id}',
        data: uom.toJson(),
      );
      return UomModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update UOM');
    }
  }

  Future<void> deleteUom(String id) async {
    try {
      await _dio.delete('${ApiConstants.uomEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete UOM');
    }
  }
}
