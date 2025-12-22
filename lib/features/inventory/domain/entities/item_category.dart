import 'package:equatable/equatable.dart';

/// Domain entity representing an item category
class ItemCategory extends Equatable {
  final int? id;
  final String? name;
  final ItemCategory? parent;

  const ItemCategory({
    this.id,
    this.name,
    this.parent,
  });

  @override
  List<Object?> get props => [id, name, parent];

  ItemCategory copyWith({
    int? id,
    String? name,
    ItemCategory? parent,
  }) {
    return ItemCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      parent: parent ?? this.parent,
    );
  }
}
