import 'package:equatable/equatable.dart';

/// Domain entity representing an inventory group
class InventoryGroup extends Equatable {
  final int? id;
  final String? name;
  final InventoryGroup? parent;

  const InventoryGroup({
    this.id,
    this.name,
    this.parent,
  });

  @override
  List<Object?> get props => [id, name, parent];

  InventoryGroup copyWith({
    int? id,
    String? name,
    InventoryGroup? parent,
  }) {
    return InventoryGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      parent: parent ?? this.parent,
    );
  }
}
