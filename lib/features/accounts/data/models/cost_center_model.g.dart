// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_center_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostCenterModel _$CostCenterModelFromJson(Map<String, dynamic> json) =>
    CostCenterModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String?,
      parentCenterId: (json['parentCenterId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CostCenterModelToJson(CostCenterModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'parentCenterId': instance.parentCenterId,
    };
