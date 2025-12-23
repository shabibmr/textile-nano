part of 'inventory_bloc.dart';

abstract class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object> get props => [];
}

class LoadInventoryEvent extends InventoryEvent {
  const LoadInventoryEvent();
}

class AddProductEvent extends InventoryEvent {
  final Item product;
  const AddProductEvent(this.product);

  @override
  List<Object> get props => [product];
}

class UpdateProductEvent extends InventoryEvent {
  final Item product;
  const UpdateProductEvent(this.product);

  @override
  List<Object> get props => [product];
}

class DeleteProductEvent extends InventoryEvent {
  final String id;
  const DeleteProductEvent(this.id);

  @override
  List<Object> get props => [id];
}

class AddUomEvent extends InventoryEvent {
  final Uom uom;
  const AddUomEvent(this.uom);

  @override
  List<Object> get props => [uom];
}

class UpdateUomEvent extends InventoryEvent {
  final Uom uom;
  const UpdateUomEvent(this.uom);

  @override
  List<Object> get props => [uom];
}

class DeleteUomEvent extends InventoryEvent {
  final String id;
  const DeleteUomEvent(this.id);

  @override
  List<Object> get props => [id];
}

class AddInventoryGroupEvent extends InventoryEvent {
  final InventoryGroup group;
  const AddInventoryGroupEvent(this.group);

  @override
  List<Object> get props => [group];
}

class UpdateInventoryGroupEvent extends InventoryEvent {
  final InventoryGroup group;
  const UpdateInventoryGroupEvent(this.group);

  @override
  List<Object> get props => [group];
}

class DeleteInventoryGroupEvent extends InventoryEvent {
  final String id;
  const DeleteInventoryGroupEvent(this.id);

  @override
  List<Object> get props => [id];
}
