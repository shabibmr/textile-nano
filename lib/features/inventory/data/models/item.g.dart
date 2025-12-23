// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Item _$ItemFromJson(Map<String, dynamic> json) => Item(
  itemId: (json['item_id'] as num?)?.toInt(),
  itemName: json['item_name'] as String,
  itemNameLocal: json['item_name_local'] as String?,
  itemCode: json['item_code'] as String?,
  skuCode: json['sku_code'] as String?,
  barcode: json['barcode'] as String?,
  group: Item._groupFromJson(json['group_id']),
  category: Item._categoryFromJson(json['category_id']),
  brand: Item._brandFromJson(json['brand_id']),
  defaultUom: Item._defaultUomFromJson(json['default_uom_id']),
  tax: Item._taxFromJson(json['tax_id']),
  godown: Item._godownFromJson(json['godown_id']),
  description: json['description'] as String?,
  hsnCode: json['hsn_code'] as String?,
  stdCost: (json['std_cost'] as num?)?.toDouble(),
  defaultPrice: (json['default_price'] as num?)?.toDouble(),
  reorderLevel: (json['reorder_level'] as num?)?.toDouble(),
  shelfLifeDays: (json['shelf_life_days'] as num?)?.toInt(),
  warrantyDays: (json['warranty_days'] as num?)?.toInt(),
  weight: (json['weight'] as num?)?.toDouble(),
  isSalesItem: json['is_sales_item'] as bool? ?? true,
  isPurchaseItem: json['is_purchase_item'] as bool? ?? true,
  isStockMonitored: json['is_stock_monitored'] as bool? ?? true,
  isBatchProcessed: json['is_batch_processed'] as bool? ?? false,
  isSerialNumbered: json['is_serial_numbered'] as bool? ?? false,
  displayImageUrl: json['display_image_url'] as String?,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$ItemToJson(Item instance) => <String, dynamic>{
  'item_id': instance.itemId,
  'item_name': instance.itemName,
  'item_name_local': instance.itemNameLocal,
  'item_code': instance.itemCode,
  'sku_code': instance.skuCode,
  'barcode': instance.barcode,
  'group_id': Item._groupToJson(instance.group),
  'category_id': Item._categoryToJson(instance.category),
  'brand_id': Item._brandToJson(instance.brand),
  'default_uom_id': Item._defaultUomToJson(instance.defaultUom),
  'tax_id': Item._taxToJson(instance.tax),
  'godown_id': Item._godownToJson(instance.godown),
  'description': instance.description,
  'hsn_code': instance.hsnCode,
  'std_cost': instance.stdCost,
  'default_price': instance.defaultPrice,
  'reorder_level': instance.reorderLevel,
  'shelf_life_days': instance.shelfLifeDays,
  'warranty_days': instance.warrantyDays,
  'weight': instance.weight,
  'is_sales_item': instance.isSalesItem,
  'is_purchase_item': instance.isPurchaseItem,
  'is_stock_monitored': instance.isStockMonitored,
  'is_batch_processed': instance.isBatchProcessed,
  'is_serial_numbered': instance.isSerialNumbered,
  'display_image_url': instance.displayImageUrl,
  'is_active': instance.isActive,
};
