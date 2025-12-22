// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Project _$ProjectFromJson(Map<String, dynamic> json) => Project(
  projectId: (json['project_id'] as num?)?.toInt(),
  projectName: json['project_name'] as String,
  startDate: json['start_date'] == null
      ? null
      : DateTime.parse(json['start_date'] as String),
  endDate: json['end_date'] == null
      ? null
      : DateTime.parse(json['end_date'] as String),
  status:
      $enumDecodeNullable(_$ProjectStatusEnumMap, json['status']) ??
      ProjectStatus.active,
  description: json['description'] as String?,
);

Map<String, dynamic> _$ProjectToJson(Project instance) => <String, dynamic>{
  'project_id': instance.projectId,
  'project_name': instance.projectName,
  'start_date': instance.startDate?.toIso8601String(),
  'end_date': instance.endDate?.toIso8601String(),
  'status': _$ProjectStatusEnumMap[instance.status]!,
  'description': instance.description,
};

const _$ProjectStatusEnumMap = {
  ProjectStatus.active: 'Active',
  ProjectStatus.completed: 'Completed',
  ProjectStatus.onHold: 'OnHold',
};
