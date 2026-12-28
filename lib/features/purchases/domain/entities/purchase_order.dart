import 'package:equatable/equatable.dart';
import '../../../../features/contacts/domain/entities/contact.dart';
import '../../../../features/inventory/domain/entities/product.dart';

enum PurchaseOrderStatus {
  draft,
  ordered,
  received,
  cancelled;

  String get displayName {
    switch (this) {
      case PurchaseOrderStatus.draft:
        return 'Draft';
      case PurchaseOrderStatus.ordered:
        return 'Ordered';
      case PurchaseOrderStatus.received:
        return 'Received';
      case PurchaseOrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class PurchaseOrderItem extends Equatable {
  final String id;
  final Product product;
  final double quantity;
  final double unitCost;
  final double taxAmount;

  const PurchaseOrderItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unitCost,
    this.taxAmount = 0.0,
  });

  double get subtotal => (quantity * unitCost) + taxAmount;

  @override
  List<Object?> get props => [id, product, quantity, unitCost, taxAmount];
}

class PurchaseOrder extends Equatable {
  final String id;
  final String poNumber;
  final Contact supplier;
  final DateTime orderDate;
  final List<PurchaseOrderItem> items;
  final PurchaseOrderStatus status;
  final double taxTotal;
  final String? remarks;

  /// The total held by the server, for an order read without its items.
  final double? savedTotal;

  const PurchaseOrder({
    required this.id,
    required this.poNumber,
    required this.supplier,
    required this.orderDate,
    required this.items,
    this.status = PurchaseOrderStatus.draft,
    this.taxTotal = 0.0,
    this.remarks,
    this.savedTotal,
  });

  double get totalAmount {
    if (items.isEmpty) return savedTotal ?? 0.0;
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  @override
  List<Object?> get props => [
    id,
    poNumber,
    supplier,
    orderDate,
    items,
    status,
    taxTotal,
    remarks,
    savedTotal,
  ];
}
