// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sku_property.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkuProperty _$SkuPropertyFromJson(Map<String, dynamic> json) => SkuProperty(
  propId: (json['prop_id'] as num?)?.toInt(),
  item: SkuProperty._itemFromJson(json['item_id']),
  propertyName: json['property_name'] as String?,
  propertyValue: json['property_value'] as String?,
);

Map<String, dynamic> _$SkuPropertyToJson(SkuProperty instance) =>
    <String, dynamic>{
      'prop_id': instance.propId,
      'item_id': SkuProperty._itemToJson(instance.item),
      'property_name': instance.propertyName,
      'property_value': instance.propertyValue,
    };
