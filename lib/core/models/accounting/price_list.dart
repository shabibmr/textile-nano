import 'package:json_annotation/json_annotation.dart';

part 'price_list.g.dart';

@JsonSerializable()
class PriceList {
  @JsonKey(name: 'price_list_id')
  final int? priceListId;

  @JsonKey(name: 'price_list_name')
  final String? priceListName;

  @JsonKey(name: 'valid_from')
  final DateTime? validFrom;

  @JsonKey(name: 'valid_to')
  final DateTime? validTo;

  @JsonKey(name: 'currency')
  final String currency;

  const PriceList({
    this.priceListId,
    this.priceListName,
    this.validFrom,
    this.validTo,
    this.currency = 'INR',
  });

  factory PriceList.fromJson(Map<String, dynamic> json) =>
      _$PriceListFromJson(json);

  Map<String, dynamic> toJson() => _$PriceListToJson(this);

  PriceList copyWith({
    int? priceListId,
    String? priceListName,
    DateTime? validFrom,
    DateTime? validTo,
    String? currency,
  }) {
    return PriceList(
      priceListId: priceListId ?? this.priceListId,
      priceListName: priceListName ?? this.priceListName,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      currency: currency ?? this.currency,
    );
  }
}
