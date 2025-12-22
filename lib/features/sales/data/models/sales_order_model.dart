import 'package:json_annotation/json_annotation.dart';
import '../../../../features/contacts/data/models/contact_model.dart';
import '../../../../features/inventory/data/models/item.dart';
import '../../../../features/inventory/data/mappers/inventory_mapper.dart';
import '../../domain/entities/sales_order.dart';

part 'sales_order_model.g.dart';

@JsonSerializable()
class SalesOrderItemModel {
  final String id;
  final Item product;
  final double quantity;
  final double unitPrice;
  final double taxAmount;
  final double discountAmount;

  SalesOrderItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unitPrice,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
  });

  factory SalesOrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesOrderItemModelToJson(this);

  factory SalesOrderItemModel.fromEntity(SalesOrderItem item) {
    return SalesOrderItemModel(
      id: item.id,
      product: InventoryMapper.itemToModel(item.product),
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      taxAmount: item.taxAmount,
      discountAmount: item.discountAmount,
    );
  }

  SalesOrderItem toEntity() {
    return SalesOrderItem(
      id: id,
      product: InventoryMapper.itemToEntity(product),
      quantity: quantity,
      unitPrice: unitPrice,
      taxAmount: taxAmount,
      discountAmount: discountAmount,
    );
  }
}

@JsonSerializable()
class SalesOrderModel {
  final String id;
  final String orderNumber;
  final ContactModel customer;
  final DateTime orderDate;
  final List<SalesOrderItemModel> items;
  final SalesOrderStatus status;
  final double taxTotal;
  final double discountTotal;
  final String? remarks;

  SalesOrderModel({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.orderDate,
    required this.items,
    required this.status,
    this.taxTotal = 0.0,
    this.discountTotal = 0.0,
    this.remarks,
  });

  factory SalesOrderModel.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$SalesOrderModelToJson(this);

  factory SalesOrderModel.fromEntity(SalesOrder order) {
    return SalesOrderModel(
      id: order.id,
      orderNumber: order.orderNumber,
      customer: ContactModel.fromEntity(order.customer),
      orderDate: order.orderDate,
      items: order.items.map((i) => SalesOrderItemModel.fromEntity(i)).toList(),
      status: order.status,
      taxTotal: order.taxTotal,
      discountTotal: order.discountTotal,
      remarks: order.remarks,
    );
  }

  SalesOrder toEntity() {
    return SalesOrder(
      id: id,
      orderNumber: orderNumber,
      customer: customer.toEntity(),
      orderDate: orderDate,
      items: items.map((i) => i.toEntity()).toList(),
      status: status,
      taxTotal: taxTotal,
      discountTotal: discountTotal,
      remarks: remarks,
    );
  }
}
