// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_list_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceListEntry _$PriceListEntryFromJson(Map<String, dynamic> json) =>
    PriceListEntry(
      entryId: (json['entry_id'] as num?)?.toInt(),
      priceListId: (json['price_list_id'] as num?)?.toInt(),
      itemId: (json['item_id'] as num?)?.toInt(),
      rate: (json['rate'] as num?)?.toDouble(),
      minQuantity: (json['min_quantity'] as num?)?.toDouble() ?? 1,
    );

Map<String, dynamic> _$PriceListEntryToJson(PriceListEntry instance) =>
    <String, dynamic>{
      'entry_id': instance.entryId,
      'price_list_id': instance.priceListId,
      'item_id': instance.itemId,
      'rate': instance.rate,
      'min_quantity': instance.minQuantity,
    };
