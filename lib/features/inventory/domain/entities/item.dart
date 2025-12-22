import 'package:equatable/equatable.dart';
import 'inventory_group.dart';
import 'item_category.dart';
import 'brand.dart';
import 'uom.dart';
import 'tax_master.dart';
import 'godown.dart';

/// Domain entity representing a product/item
/// 
/// This is separate from the data model and contains only business logic
class Item extends Equatable {
  final int? id;
  final String name;
  final String? nameLocal;
  final String? code;
  final String? skuCode;
  final String? barcode;
  final String? description;
  final String? hsnCode;
  
  // Relationships
  final InventoryGroup? group;
  final ItemCategory? category;
  final Brand? brand;
  final Uom? defaultUom;
  final TaxMaster? tax;
  final Godown? godown;
  
  // Pricing
  final double? standardCost;
  final double? defaultPrice;
  
  // Inventory
  final double? reorderLevel;
  final int? shelfLifeDays;
  final int? warrantyDays;
  final double? weight;
  
  // Flags
  final bool isSalesItem;
  final bool isPurchaseItem;
  final bool isStockMonitored;
  final bool isBatchProcessed;
  final bool isSerialNumbered;
  final bool isActive;
  
  // Media
  final String? displayImageUrl;

  const Item({
    this.id,
    required this.name,
    this.nameLocal,
    this.code,
    this.skuCode,
    this.barcode,
    this.group,
    this.category,
    this.brand,
    this.defaultUom,
    this.tax,
    this.godown,
    this.description,
    this.hsnCode,
    this.standardCost,
    this.defaultPrice,
    this.reorderLevel,
    this.shelfLifeDays,
    this.warrantyDays,
    this.weight,
    this.isSalesItem = true,
    this.isPurchaseItem = true,
    this.isStockMonitored = true,
    this.isBatchProcessed = false,
    this.isSerialNumbered = false,
    this.isActive = true,
    this.displayImageUrl,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        nameLocal,
        code,
        skuCode,
        barcode,
        group,
        category,
        brand,
        defaultUom,
        tax,
        godown,
        description,
        hsnCode,
        standardCost,
        defaultPrice,
        reorderLevel,
        shelfLifeDays,
        warrantyDays,
        weight,
        isSalesItem,
        isPurchaseItem,
        isStockMonitored,
        isBatchProcessed,
        isSerialNumbered,
        isActive,
        displayImageUrl,
      ];

  Item copyWith({
    int? id,
    String? name,
    String? nameLocal,
    String? code,
    String? skuCode,
    String? barcode,
    InventoryGroup? group,
    ItemCategory? category,
    Brand? brand,
    Uom? defaultUom,
    TaxMaster? tax,
    Godown? godown,
    String? description,
    String? hsnCode,
    double? standardCost,
    double? defaultPrice,
    double? reorderLevel,
    int? shelfLifeDays,
    int? warrantyDays,
    double? weight,
    bool? isSalesItem,
    bool? isPurchaseItem,
    bool? isStockMonitored,
    bool? isBatchProcessed,
    bool? isSerialNumbered,
    bool? isActive,
    String? displayImageUrl,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      nameLocal: nameLocal ?? this.nameLocal,
      code: code ?? this.code,
      skuCode: skuCode ?? this.skuCode,
      barcode: barcode ?? this.barcode,
      group: group ?? this.group,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      defaultUom: defaultUom ?? this.defaultUom,
      tax: tax ?? this.tax,
      godown: godown ?? this.godown,
      description: description ?? this.description,
      hsnCode: hsnCode ?? this.hsnCode,
      standardCost: standardCost ?? this.standardCost,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      shelfLifeDays: shelfLifeDays ?? this.shelfLifeDays,
      warrantyDays: warrantyDays ?? this.warrantyDays,
      weight: weight ?? this.weight,
      isSalesItem: isSalesItem ?? this.isSalesItem,
      isPurchaseItem: isPurchaseItem ?? this.isPurchaseItem,
      isStockMonitored: isStockMonitored ?? this.isStockMonitored,
      isBatchProcessed: isBatchProcessed ?? this.isBatchProcessed,
      isSerialNumbered: isSerialNumbered ?? this.isSerialNumbered,
      isActive: isActive ?? this.isActive,
      displayImageUrl: displayImageUrl ?? this.displayImageUrl,
    );
  }
}

/// Type alias for backward compatibility
typedef Product = Item;
