import 'package:json_annotation/json_annotation.dart';

part 'item_category.g.dart';

@JsonSerializable()
class ItemCategory {
  @JsonKey(name: 'category_id')
  final int? categoryId;

  @JsonKey(name: 'category_name')
  final String? categoryName;

  @JsonKey(
    name: 'parent_category_id',
    fromJson: _parentFromJson,
    toJson: _parentToJson,
  )
  final ItemCategory? parent;

  const ItemCategory({
    this.categoryId,
    this.categoryName,
    this.parent,
  });

  // JSON converter helpers
  static ItemCategory? _parentFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return ItemCategory.fromJson(json);
    if (json is int) return ItemCategory(categoryId: json);
    return null;
  }

  static dynamic _parentToJson(ItemCategory? parent) => parent?.categoryId;

  factory ItemCategory.fromJson(Map<String, dynamic> json) =>
      _$ItemCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$ItemCategoryToJson(this);

  ItemCategory copyWith({
    int? categoryId,
    String? categoryName,
    ItemCategory? parent,
  }) {
    return ItemCategory(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      parent: parent ?? this.parent,
    );
  }
}
