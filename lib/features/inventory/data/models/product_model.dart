import '../../domain/entities/product.dart';
import 'uom_model.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String sku;
  final String type;
  final UomModel uom;
  final double purchasePrice;
  final double salesPrice;
  final double currentStock;
  final bool isActive;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.sku,
    required this.type,
    required this.uom,
    required this.purchasePrice,
    required this.salesPrice,
    required this.currentStock,
    this.isActive = true,
  });

  Product toEntity() {
    return Product(
      id: id,
      name: name,
      description: description,
      sku: sku,
      type: _parseType(type),
      uom: uom.toEntity(),
      purchasePrice: purchasePrice,
      salesPrice: salesPrice,
      currentStock: currentStock,
      isActive: isActive,
    );
  }

  ProductType _parseType(String type) {
    if (type == 'rawMaterial') return ProductType.rawMaterial;
    return ProductType.salesGood;
  }

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      name: product.name,
      description: product.description,
      sku: product.sku,
      type: product.type.name,
      uom: UomModel.fromEntity(product.uom),
      purchasePrice: product.purchasePrice,
      salesPrice: product.salesPrice,
      currentStock: product.currentStock,
      isActive: product.isActive,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      sku: json['sku'] as String,
      type: json['type'] as String,
      uom: UomModel.fromJson(json['uom'] as Map<String, dynamic>),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      salesPrice: (json['salesPrice'] as num).toDouble(),
      currentStock: (json['currentStock'] as num).toDouble(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sku': sku,
      'type': type,
      'uom': uom.toJson(),
      'purchasePrice': purchasePrice,
      'salesPrice': salesPrice,
      'currentStock': currentStock,
      'isActive': isActive,
    };
  }
}
