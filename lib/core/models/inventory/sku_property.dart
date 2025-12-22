import 'package:json_annotation/json_annotation.dart';
import 'item.dart';

part 'sku_property.g.dart';

@JsonSerializable()
class SkuProperty {
  @JsonKey(name: 'prop_id')
  final int? propId;

  @JsonKey(
    name: 'item_id',
    fromJson: _itemFromJson,
    toJson: _itemToJson,
  )
  final Item item;

  @JsonKey(name: 'property_name')
  final String? propertyName;

  @JsonKey(name: 'property_value')
  final String? propertyValue;

  const SkuProperty({
    this.propId,
    required this.item,
    this.propertyName,
    this.propertyValue,
  });

  // JSON converter helpers
  static Item _itemFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return Item.fromJson(json);
    if (json is int) return Item(itemId: json, itemName: '');
    throw Exception('Invalid item data');
  }

  static dynamic _itemToJson(Item item) => item.itemId;

  factory SkuProperty.fromJson(Map<String, dynamic> json) =>
      _$SkuPropertyFromJson(json);

  Map<String, dynamic> toJson() => _$SkuPropertyToJson(this);

  SkuProperty copyWith({
    int? propId,
    Item? item,
    String? propertyName,
    String? propertyValue,
  }) {
    return SkuProperty(
      propId: propId ?? this.propId,
      item: item ?? this.item,
      propertyName: propertyName ?? this.propertyName,
      propertyValue: propertyValue ?? this.propertyValue,
    );
  }
}
