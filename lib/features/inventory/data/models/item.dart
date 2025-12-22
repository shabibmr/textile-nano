import 'package:json_annotation/json_annotation.dart';
import 'inventory_group.dart';
import 'item_category.dart';
import 'brand.dart';
import 'uom.dart';
import 'tax_master.dart';
import 'godown.dart';

part 'item.g.dart';

@JsonSerializable()
class Item {
  @JsonKey(name: 'item_id')
  final int? itemId;

  @JsonKey(name: 'item_name')
  final String itemName;

  @JsonKey(name: 'item_name_local')
  final String? itemNameLocal;

  @JsonKey(name: 'item_code')
  final String? itemCode;

  @JsonKey(name: 'sku_code')
  final String? skuCode;

  @JsonKey(name: 'barcode')
  final String? barcode;

  @JsonKey(
    name: 'group_id',
    fromJson: _groupFromJson,
    toJson: _groupToJson,
  )
  final InventoryGroup? group;

  @JsonKey(
    name: 'category_id',
    fromJson: _categoryFromJson,
    toJson: _categoryToJson,
  )
  final ItemCategory? category;

  @JsonKey(
    name: 'brand_id',
    fromJson: _brandFromJson,
    toJson: _brandToJson,
  )
  final Brand? brand;

  @JsonKey(
    name: 'default_uom_id',
    fromJson: _defaultUomFromJson,
    toJson: _defaultUomToJson,
  )
  final Uom? defaultUom;

  @JsonKey(
    name: 'tax_id',
    fromJson: _taxFromJson,
    toJson: _taxToJson,
  )
  final TaxMaster? tax;

  @JsonKey(
    name: 'godown_id',
    fromJson: _godownFromJson,
    toJson: _godownToJson,
  )
  final Godown? godown;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'hsn_code')
  final String? hsnCode;

  @JsonKey(name: 'std_cost')
  final double? stdCost;

  @JsonKey(name: 'default_price')
  final double? defaultPrice;

  @JsonKey(name: 'reorder_level')
  final double? reorderLevel;

  @JsonKey(name: 'shelf_life_days')
  final int? shelfLifeDays;

  @JsonKey(name: 'warranty_days')
  final int? warrantyDays;

  @JsonKey(name: 'weight')
  final double? weight;

  @JsonKey(name: 'is_sales_item')
  final bool isSalesItem;

  @JsonKey(name: 'is_purchase_item')
  final bool isPurchaseItem;

  @JsonKey(name: 'is_stock_monitored')
  final bool isStockMonitored;

  @JsonKey(name: 'is_batch_processed')
  final bool isBatchProcessed;

  @JsonKey(name: 'is_serial_numbered')
  final bool isSerialNumbered;

  @JsonKey(name: 'display_image_url')
  final String? displayImageUrl;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const Item({
    this.itemId,
    required this.itemName,
    this.itemNameLocal,
    this.itemCode,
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
    this.stdCost,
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
    this.displayImageUrl,
    this.isActive = true,
  });

  // JSON converter helpers
  static InventoryGroup? _groupFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return InventoryGroup.fromJson(json);
    if (json is int) return InventoryGroup(groupId: json);
    return null;
  }

  static dynamic _groupToJson(InventoryGroup? group) => group?.groupId;

  static ItemCategory? _categoryFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return ItemCategory.fromJson(json);
    if (json is int) return ItemCategory(categoryId: json);
    return null;
  }

  static dynamic _categoryToJson(ItemCategory? category) => category?.categoryId;

  static Brand? _brandFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Brand.fromJson(json);
    if (json is int) return Brand(brandId: json);
    return null;
  }

  static dynamic _brandToJson(Brand? brand) => brand?.brandId;

  static Uom? _defaultUomFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Uom.fromJson(json);
    if (json is int) return Uom(uomId: json, uomName: '', decimalPoints: 0);
    return null;
  }

  static dynamic _defaultUomToJson(Uom? uom) => uom?.uomId;

  static TaxMaster? _taxFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return TaxMaster.fromJson(json);
    if (json is int) return TaxMaster(taxId: json);
    return null;
  }

  static dynamic _taxToJson(TaxMaster? tax) => tax?.taxId;

  static Godown? _godownFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Godown.fromJson(json);
    if (json is int) return Godown(godownId: json);
    return null;
  }

  static dynamic _godownToJson(Godown? godown) => godown?.godownId;

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);

  Map<String, dynamic> toJson() => _$ItemToJson(this);

  Item copyWith({
    int? itemId,
    String? itemName,
    String? itemNameLocal,
    String? itemCode,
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
    double? stdCost,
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
    String? displayImageUrl,
    bool? isActive,
  }) {
    return Item(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemNameLocal: itemNameLocal ?? this.itemNameLocal,
      itemCode: itemCode ?? this.itemCode,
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
      stdCost: stdCost ?? this.stdCost,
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
      displayImageUrl: displayImageUrl ?? this.displayImageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
