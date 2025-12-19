import 'package:equatable/equatable.dart';
import '../../domain/entities/purchase_order.dart';

abstract class PurchaseEvent extends Equatable {
  const PurchaseEvent();

  @override
  List<Object?> get props => [];
}

class LoadPurchaseOrdersEvent extends PurchaseEvent {
  const LoadPurchaseOrdersEvent();
}

class CreatePurchaseOrderEvent extends PurchaseEvent {
  final PurchaseOrder order;
  const CreatePurchaseOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class UpdatePurchaseOrderEvent extends PurchaseEvent {
  final PurchaseOrder order;
  const UpdatePurchaseOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class DeletePurchaseOrderEvent extends PurchaseEvent {
  final String id;
  const DeletePurchaseOrderEvent(this.id);

  @override
  List<Object?> get props => [id];
}
