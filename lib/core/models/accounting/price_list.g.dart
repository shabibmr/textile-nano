// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceList _$PriceListFromJson(Map<String, dynamic> json) => PriceList(
  priceListId: (json['price_list_id'] as num?)?.toInt(),
  priceListName: json['price_list_name'] as String?,
  validFrom: json['valid_from'] == null
      ? null
      : DateTime.parse(json['valid_from'] as String),
  validTo: json['valid_to'] == null
      ? null
      : DateTime.parse(json['valid_to'] as String),
  currency: json['currency'] as String? ?? 'INR',
);

Map<String, dynamic> _$PriceListToJson(PriceList instance) => <String, dynamic>{
  'price_list_id': instance.priceListId,
  'price_list_name': instance.priceListName,
  'valid_from': instance.validFrom?.toIso8601String(),
  'valid_to': instance.validTo?.toIso8601String(),
  'currency': instance.currency,
};
