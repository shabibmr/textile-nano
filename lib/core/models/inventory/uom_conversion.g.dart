// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uom_conversion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UomConversion _$UomConversionFromJson(Map<String, dynamic> json) =>
    UomConversion(
      conversionId: (json['conversion_id'] as num?)?.toInt(),
      fromUom: UomConversion._fromUomFromJson(json['from_uom_id']),
      toUom: UomConversion._toUomFromJson(json['to_uom_id']),
      conversionFactor: (json['conversion_factor'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$UomConversionToJson(UomConversion instance) =>
    <String, dynamic>{
      'conversion_id': instance.conversionId,
      'from_uom_id': UomConversion._fromUomToJson(instance.fromUom),
      'to_uom_id': UomConversion._toUomToJson(instance.toUom),
      'conversion_factor': instance.conversionFactor,
    };
