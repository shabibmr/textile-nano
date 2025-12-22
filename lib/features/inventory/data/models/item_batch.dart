import 'package:json_annotation/json_annotation.dart';
import 'item.dart';

part 'item_batch.g.dart';

@JsonSerializable()
class ItemBatch {
  @JsonKey(name: 'batch_id')
  final int? batchId;

  @JsonKey(
    name: 'item_id',
    fromJson: _itemFromJson,
    toJson: _itemToJson,
  )
  final Item item;

  @JsonKey(name: 'batch_no')
  final String batchNo;

  @JsonKey(name: 'mfg_date')
  final DateTime? mfgDate;

  @JsonKey(name: 'expiry_date')
  final DateTime? expiryDate;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const ItemBatch({
    this.batchId,
    required this.item,
    required this.batchNo,
    this.mfgDate,
    this.expiryDate,
    this.isActive = true,
  });

  // JSON converter helpers
  static Item _itemFromJson(dynamic json) {
    if (json is Map<String, dynamic>) return Item.fromJson(json);
    if (json is int) return Item(itemId: json, itemName: '');
    throw Exception('Invalid item data');
  }

  static dynamic _itemToJson(Item item) => item.itemId;

  factory ItemBatch.fromJson(Map<String, dynamic> json) =>
      _$ItemBatchFromJson(json);

  Map<String, dynamic> toJson() => _$ItemBatchToJson(this);

  ItemBatch copyWith({
    int? batchId,
    Item? item,
    String? batchNo,
    DateTime? mfgDate,
    DateTime? expiryDate,
    bool? isActive,
  }) {
    return ItemBatch(
      batchId: batchId ?? this.batchId,
      item: item ?? this.item,
      batchNo: batchNo ?? this.batchNo,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
