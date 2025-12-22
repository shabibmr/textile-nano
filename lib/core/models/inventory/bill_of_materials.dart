import 'package:json_annotation/json_annotation.dart';
import 'item.dart';
import 'uom.dart';

part 'bill_of_materials.g.dart';

@JsonSerializable()
class BillOfMaterials {
  @JsonKey(name: 'bom_id')
  final int? bomId;

  @JsonKey(
    name: 'finished_item_id',
    fromJson: _finishedItemFromJson,
    toJson: _finishedItemToJson,
  )
  final Item? finishedItem;

  @JsonKey(
    name: 'raw_item_id',
    fromJson: _rawItemFromJson,
    toJson: _rawItemToJson,
  )
  final Item? rawItem;

  @JsonKey(name: 'quantity')
  final double? quantity;

  @JsonKey(
    name: 'uom_id',
    fromJson: _uomFromJson,
    toJson: _uomToJson,
  )
  final Uom? uom;

  const BillOfMaterials({
    this.bomId,
    this.finishedItem,
    this.rawItem,
    this.quantity,
    this.uom,
  });

  // JSON converter helpers
  static Item? _finishedItemFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Item.fromJson(json);
    if (json is int) return Item(itemId: json, itemName: '');
    return null;
  }

  static dynamic _finishedItemToJson(Item? item) => item?.itemId;

  static Item? _rawItemFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Item.fromJson(json);
    if (json is int) return Item(itemId: json, itemName: '');
    return null;
  }

  static dynamic _rawItemToJson(Item? item) => item?.itemId;

  static Uom? _uomFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return Uom.fromJson(json);
    if (json is int) return Uom(uomId: json, uomName: '', decimalPoints: 0);
    return null;
  }

  static dynamic _uomToJson(Uom? uom) => uom?.uomId;

  factory BillOfMaterials.fromJson(Map<String, dynamic> json) =>
      _$BillOfMaterialsFromJson(json);

  Map<String, dynamic> toJson() => _$BillOfMaterialsToJson(this);

  BillOfMaterials copyWith({
    int? bomId,
    Item? finishedItem,
    Item? rawItem,
    double? quantity,
    Uom? uom,
  }) {
    return BillOfMaterials(
      bomId: bomId ?? this.bomId,
      finishedItem: finishedItem ?? this.finishedItem,
      rawItem: rawItem ?? this.rawItem,
      quantity: quantity ?? this.quantity,
      uom: uom ?? this.uom,
    );
  }
}
