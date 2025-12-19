// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountModel _$AccountModelFromJson(Map<String, dynamic> json) => AccountModel(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String,
  type: $enumDecode(_$AccountTypeEnumMap, json['type']),
  parentAccountId: json['parentAccountId'] as String?,
  description: json['description'] as String?,
  currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
  isActive: json['isActive'] as bool? ?? true,
);

Map<String, dynamic> _$AccountModelToJson(AccountModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'type': _$AccountTypeEnumMap[instance.type]!,
      'parentAccountId': instance.parentAccountId,
      'description': instance.description,
      'currentBalance': instance.currentBalance,
      'isActive': instance.isActive,
    };

const _$AccountTypeEnumMap = {
  AccountType.asset: 'asset',
  AccountType.liability: 'liability',
  AccountType.equity: 'equity',
  AccountType.income: 'income',
  AccountType.expense: 'expense',
};
