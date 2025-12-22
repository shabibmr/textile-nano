import 'package:json_annotation/json_annotation.dart';

part 'price_list_entry.g.dart';

@JsonSerializable()
class PriceListEntry {
  @JsonKey(name: 'entry_id')
  final int? entryId;

  @JsonKey(name: 'price_list_id')
  final int? priceListId;

  @JsonKey(name: 'item_id')
  final int? itemId;

  @JsonKey(name: 'rate')
  final double? rate;

  @JsonKey(name: 'min_quantity')
  final double minQuantity;

  const PriceListEntry({
    this.entryId,
    this.priceListId,
    this.itemId,
    this.rate,
    this.minQuantity = 1,
  });

  factory PriceListEntry.fromJson(Map<String, dynamic> json) =>
      _$PriceListEntryFromJson(json);

  Map<String, dynamic> toJson() => _$PriceListEntryToJson(this);

  PriceListEntry copyWith({
    int? entryId,
    int? priceListId,
    int? itemId,
    double? rate,
    double? minQuantity,
  }) {
    return PriceListEntry(
      entryId: entryId ?? this.entryId,
      priceListId: priceListId ?? this.priceListId,
      itemId: itemId ?? this.itemId,
      rate: rate ?? this.rate,
      minQuantity: minQuantity ?? this.minQuantity,
    );
  }
}
