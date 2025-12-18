import 'package:equatable/equatable.dart';
import 'uom.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String description;
  final String sku;
  final ProductType type;
  final Uom uom;
  final double purchasePrice;
  final double salesPrice;
  final double currentStock;
  final bool isActive;

  const Product({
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

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    sku,
    type,
    uom,
    purchasePrice,
    salesPrice,
    currentStock,
    isActive,
  ];
}

enum ProductType {
  rawMaterial,
  salesGood;

  String get displayName {
    switch (this) {
      case ProductType.rawMaterial:
        return 'Raw Material';
      case ProductType.salesGood:
        return 'Sales Good';
    }
  }
}
