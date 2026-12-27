import 'package:equatable/equatable.dart';
import '../../../../features/contacts/domain/entities/contact.dart';
import '../../../../features/inventory/domain/entities/product.dart';

enum SalesOrderStatus {
  draft,
  pending,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case SalesOrderStatus.draft:
        return 'Draft';
      case SalesOrderStatus.pending:
        return 'Pending';
      case SalesOrderStatus.completed:
        return 'Completed';
      case SalesOrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class SalesOrderItem extends Equatable {
  final String id;
  final Product product;
  final double quantity;
  final double unitPrice;
  final double taxAmount;
  final double discountAmount;

  const SalesOrderItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unitPrice,
    this.taxAmount = 0.0,
    this.discountAmount = 0.0,
  });

  double get subtotal => (quantity * unitPrice) + taxAmount - discountAmount;

  @override
  List<Object?> get props => [
    id,
    product,
    quantity,
    unitPrice,
    taxAmount,
    discountAmount,
  ];
}

class SalesOrder extends Equatable {
  final String id;
  final String orderNumber;
  final Contact customer;
  final DateTime orderDate;
  final List<SalesOrderItem> items;
  final SalesOrderStatus status;
  final double taxTotal;
  final double discountTotal;
  final String? remarks;

  /// The total held by the server, for an order read without its items.
  final double? savedTotal;

  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.orderDate,
    required this.items,
    this.status = SalesOrderStatus.draft,
    this.taxTotal = 0.0,
    this.discountTotal = 0.0,
    this.remarks,
    this.savedTotal,
  });

  double get totalAmount {
    if (items.isEmpty) return savedTotal ?? 0.0;
    double itemTotals = items.fold(0.0, (sum, item) => sum + item.subtotal);
    return itemTotals;
  }

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customer,
    orderDate,
    items,
    status,
    taxTotal,
    discountTotal,
    remarks,
    savedTotal,
  ];
}
