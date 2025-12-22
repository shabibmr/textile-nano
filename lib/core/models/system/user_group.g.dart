// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserGroup _$UserGroupFromJson(Map<String, dynamic> json) => UserGroup(
  groupId: (json['group_id'] as num?)?.toInt(),
  groupName: json['group_name'] as String,
  description: json['description'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  createdBy: (json['created_by'] as num?)?.toInt(),
  modifiedAt: json['modified_at'] == null
      ? null
      : DateTime.parse(json['modified_at'] as String),
  modifiedBy: (json['modified_by'] as num?)?.toInt(),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$UserGroupToJson(UserGroup instance) => <String, dynamic>{
  'group_id': instance.groupId,
  'group_name': instance.groupName,
  'description': instance.description,
  'created_at': instance.createdAt?.toIso8601String(),
  'created_by': instance.createdBy,
  'modified_at': instance.modifiedAt?.toIso8601String(),
  'modified_by': instance.modifiedBy,
  'is_active': instance.isActive,
};
