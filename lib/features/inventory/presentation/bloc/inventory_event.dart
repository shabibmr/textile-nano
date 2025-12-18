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
  final Product product;
  const AddProductEvent(this.product);

  @override
  List<Object> get props => [product];
}

class UpdateProductEvent extends InventoryEvent {
  final Product product;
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
