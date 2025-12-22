// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InventoryGroup _$InventoryGroupFromJson(Map<String, dynamic> json) =>
    InventoryGroup(
      groupId: (json['group_id'] as num?)?.toInt(),
      groupName: json['group_name'] as String?,
      parent: InventoryGroup._parentFromJson(json['parent_group_id']),
    );

Map<String, dynamic> _$InventoryGroupToJson(InventoryGroup instance) =>
    <String, dynamic>{
      'group_id': instance.groupId,
      'group_name': instance.groupName,
      'parent_group_id': InventoryGroup._parentToJson(instance.parent),
    };
