// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uom.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Uom _$UomFromJson(Map<String, dynamic> json) => Uom(
  uomId: (json['uom_id'] as num?)?.toInt(),
  uomName: json['uom_name'] as String,
  uomSymbol: json['uom_symbol'] as String?,
  decimalPoints: (json['decimal_points'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$UomToJson(Uom instance) => <String, dynamic>{
  'uom_id': instance.uomId,
  'uom_name': instance.uomName,
  'uom_symbol': instance.uomSymbol,
  'decimal_points': instance.decimalPoints,
};
