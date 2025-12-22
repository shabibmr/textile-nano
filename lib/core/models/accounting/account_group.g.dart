// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountGroup _$AccountGroupFromJson(Map<String, dynamic> json) => AccountGroup(
  groupId: (json['group_id'] as num?)?.toInt(),
  groupName: json['group_name'] as String?,
  parent: AccountGroup._parentFromJson(json['parent_group_id']),
  nature: $enumDecodeNullable(_$AccountNatureEnumMap, json['nature']),
);

Map<String, dynamic> _$AccountGroupToJson(AccountGroup instance) =>
    <String, dynamic>{
      'group_id': instance.groupId,
      'group_name': instance.groupName,
      'parent_group_id': AccountGroup._parentToJson(instance.parent),
      'nature': _$AccountNatureEnumMap[instance.nature],
    };

const _$AccountNatureEnumMap = {
  AccountNature.assets: 'Assets',
  AccountNature.liabilities: 'Liabilities',
  AccountNature.income: 'Income',
  AccountNature.expenses: 'Expenses',
};
