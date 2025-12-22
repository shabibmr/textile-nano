// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'designation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Designation _$DesignationFromJson(Map<String, dynamic> json) => Designation(
  designationId: (json['designation_id'] as num?)?.toInt(),
  designationName: json['designation_name'] as String,
  parent: Designation._parentFromJson(json['parent_designation_id']),
  description: json['description'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$DesignationToJson(Designation instance) =>
    <String, dynamic>{
      'designation_id': instance.designationId,
      'designation_name': instance.designationName,
      'parent_designation_id': Designation._parentToJson(instance.parent),
      'description': instance.description,
      'created_at': instance.createdAt?.toIso8601String(),
    };
