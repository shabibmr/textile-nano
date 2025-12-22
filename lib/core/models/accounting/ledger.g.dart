// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Ledger _$LedgerFromJson(Map<String, dynamic> json) => Ledger(
  ledgerId: (json['ledger_id'] as num?)?.toInt(),
  ledgerName: json['ledger_name'] as String,
  groupId: (json['group_id'] as num?)?.toInt(),
  contactId: (json['contact_id'] as num?)?.toInt(),
  openingBalanceValue:
      (json['opening_balance_value'] as num?)?.toDouble() ?? 0.00,
  openingBalanceType: $enumDecodeNullable(
    _$BalanceTypeEnumMap,
    json['opening_balance_type'],
  ),
  openingBalanceDate: json['opening_balance_date'] == null
      ? null
      : DateTime.parse(json['opening_balance_date'] as String),
  isBankAccount: json['is_bank_account'] as bool? ?? false,
  isCashAccount: json['is_cash_account'] as bool? ?? false,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$LedgerToJson(Ledger instance) => <String, dynamic>{
  'ledger_id': instance.ledgerId,
  'ledger_name': instance.ledgerName,
  'group_id': instance.groupId,
  'contact_id': instance.contactId,
  'opening_balance_value': instance.openingBalanceValue,
  'opening_balance_type': _$BalanceTypeEnumMap[instance.openingBalanceType],
  'opening_balance_date': instance.openingBalanceDate?.toIso8601String(),
  'is_bank_account': instance.isBankAccount,
  'is_cash_account': instance.isCashAccount,
  'created_at': instance.createdAt?.toIso8601String(),
  'is_active': instance.isActive,
};

const _$BalanceTypeEnumMap = {
  BalanceType.debit: 'Dr',
  BalanceType.credit: 'Cr',
};
