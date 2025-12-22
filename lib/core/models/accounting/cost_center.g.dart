// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_center.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostCenter _$CostCenterFromJson(Map<String, dynamic> json) => CostCenter(
  costCenterId: (json['cost_center_id'] as num?)?.toInt(),
  centerName: json['center_name'] as String,
  code: json['code'] as String?,
  parent: CostCenter._parentFromJson(json['parent_center_id']),
);

Map<String, dynamic> _$CostCenterToJson(CostCenter instance) =>
    <String, dynamic>{
      'cost_center_id': instance.costCenterId,
      'center_name': instance.centerName,
      'code': instance.code,
      'parent_center_id': CostCenter._parentToJson(instance.parent),
    };
