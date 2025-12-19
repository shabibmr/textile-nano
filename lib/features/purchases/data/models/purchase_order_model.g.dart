// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseOrderItemModel _$PurchaseOrderItemModelFromJson(
  Map<String, dynamic> json,
) => PurchaseOrderItemModel(
  id: json['id'] as String,
  product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
  quantity: (json['quantity'] as num).toDouble(),
  unitCost: (json['unitCost'] as num).toDouble(),
  taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$PurchaseOrderItemModelToJson(
  PurchaseOrderItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'product': instance.product,
  'quantity': instance.quantity,
  'unitCost': instance.unitCost,
  'taxAmount': instance.taxAmount,
};

PurchaseOrderModel _$PurchaseOrderModelFromJson(Map<String, dynamic> json) =>
    PurchaseOrderModel(
      id: json['id'] as String,
      poNumber: json['poNumber'] as String,
      supplier: ContactModel.fromJson(json['supplier'] as Map<String, dynamic>),
      orderDate: DateTime.parse(json['orderDate'] as String),
      items: (json['items'] as List<dynamic>)
          .map(
            (e) => PurchaseOrderItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      status: $enumDecode(_$PurchaseOrderStatusEnumMap, json['status']),
      taxTotal: (json['taxTotal'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String?,
    );

Map<String, dynamic> _$PurchaseOrderModelToJson(PurchaseOrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'poNumber': instance.poNumber,
      'supplier': instance.supplier,
      'orderDate': instance.orderDate.toIso8601String(),
      'items': instance.items,
      'status': _$PurchaseOrderStatusEnumMap[instance.status]!,
      'taxTotal': instance.taxTotal,
      'remarks': instance.remarks,
    };

const _$PurchaseOrderStatusEnumMap = {
  PurchaseOrderStatus.draft: 'draft',
  PurchaseOrderStatus.ordered: 'ordered',
  PurchaseOrderStatus.received: 'received',
  PurchaseOrderStatus.cancelled: 'cancelled',
};
