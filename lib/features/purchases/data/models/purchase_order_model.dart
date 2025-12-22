import 'package:json_annotation/json_annotation.dart';
import '../../../../features/contacts/data/models/contact_model.dart';
import '../../../../features/inventory/data/models/item.dart';
import '../../../../features/inventory/data/mappers/inventory_mapper.dart';
import '../../domain/entities/purchase_order.dart';

part 'purchase_order_model.g.dart';

@JsonSerializable()
class PurchaseOrderItemModel {
  final String id;
  final Item product;
  final double quantity;
  final double unitCost;
  final double taxAmount;

  PurchaseOrderItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unitCost,
    this.taxAmount = 0.0,
  });

  factory PurchaseOrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseOrderItemModelToJson(this);

  factory PurchaseOrderItemModel.fromEntity(PurchaseOrderItem item) {
    return PurchaseOrderItemModel(
      id: item.id,
      product: InventoryMapper.itemToModel(item.product),
      quantity: item.quantity,
      unitCost: item.unitCost,
      taxAmount: item.taxAmount,
    );
  }

  PurchaseOrderItem toEntity() {
    return PurchaseOrderItem(
      id: id,
      product: InventoryMapper.itemToEntity(product),
      quantity: quantity,
      unitCost: unitCost,
      taxAmount: taxAmount,
    );
  }
}

@JsonSerializable()
class PurchaseOrderModel {
  final String id;
  final String poNumber;
  final ContactModel supplier;
  final DateTime orderDate;
  final List<PurchaseOrderItemModel> items;
  final PurchaseOrderStatus status;
  final double taxTotal;
  final String? remarks;

  PurchaseOrderModel({
    required this.id,
    required this.poNumber,
    required this.supplier,
    required this.orderDate,
    required this.items,
    required this.status,
    this.taxTotal = 0.0,
    this.remarks,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseOrderModelToJson(this);

  factory PurchaseOrderModel.fromEntity(PurchaseOrder order) {
    return PurchaseOrderModel(
      id: order.id,
      poNumber: order.poNumber,
      supplier: ContactModel.fromEntity(order.supplier),
      orderDate: order.orderDate,
      items: order.items
          .map((i) => PurchaseOrderItemModel.fromEntity(i))
          .toList(),
      status: order.status,
      taxTotal: order.taxTotal,
      remarks: order.remarks,
    );
  }

  PurchaseOrder toEntity() {
    return PurchaseOrder(
      id: id,
      poNumber: poNumber,
      supplier: supplier.toEntity(),
      orderDate: orderDate,
      items: items.map((i) => i.toEntity()).toList(),
      status: status,
      taxTotal: taxTotal,
      remarks: remarks,
    );
  }
}
