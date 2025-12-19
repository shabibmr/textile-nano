// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesOrderItemModel _$SalesOrderItemModelFromJson(Map<String, dynamic> json) =>
    SalesOrderItemModel(
      id: json['id'] as String,
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$SalesOrderItemModelToJson(
  SalesOrderItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'product': instance.product,
  'quantity': instance.quantity,
  'unitPrice': instance.unitPrice,
  'taxAmount': instance.taxAmount,
  'discountAmount': instance.discountAmount,
};

SalesOrderModel _$SalesOrderModelFromJson(Map<String, dynamic> json) =>
    SalesOrderModel(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      customer: ContactModel.fromJson(json['customer'] as Map<String, dynamic>),
      orderDate: DateTime.parse(json['orderDate'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => SalesOrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: $enumDecode(_$SalesOrderStatusEnumMap, json['status']),
      taxTotal: (json['taxTotal'] as num?)?.toDouble() ?? 0.0,
      discountTotal: (json['discountTotal'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String?,
    );

Map<String, dynamic> _$SalesOrderModelToJson(SalesOrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNumber': instance.orderNumber,
      'customer': instance.customer,
      'orderDate': instance.orderDate.toIso8601String(),
      'items': instance.items,
      'status': _$SalesOrderStatusEnumMap[instance.status]!,
      'taxTotal': instance.taxTotal,
      'discountTotal': instance.discountTotal,
      'remarks': instance.remarks,
    };

const _$SalesOrderStatusEnumMap = {
  SalesOrderStatus.draft: 'draft',
  SalesOrderStatus.pending: 'pending',
  SalesOrderStatus.completed: 'completed',
  SalesOrderStatus.cancelled: 'cancelled',
};
