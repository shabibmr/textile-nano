part of 'inventory_bloc.dart';

abstract class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object> get props => [];
}

class InventoryInitial extends InventoryState {}

class InventoryLoading extends InventoryState {}

class InventoryLoaded extends InventoryState {
  final List<Item> products;
  final List<Uom> uoms;
  final List<Brand> brands;
  final List<ItemCategory> categories;
  final List<InventoryGroup> groups;
  final List<TaxMaster> taxes;
  final List<Godown> godowns;

  const InventoryLoaded({
    required this.products,
    required this.uoms,
    required this.brands,
    required this.categories,
    required this.groups,
    required this.taxes,
    required this.godowns,
  });

  @override
  List<Object> get props => [
        products,
        uoms,
        brands,
        categories,
        groups,
        taxes,
        godowns,
      ];
}

class InventoryError extends InventoryState {
  final String message;

  const InventoryError(this.message);

  @override
  List<Object> get props => [message];
}
