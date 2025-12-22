// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_ledger.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoucherLedger _$VoucherLedgerFromJson(Map<String, dynamic> json) =>
    VoucherLedger(
      detailId: (json['detail_id'] as num?)?.toInt(),
      voucherId: (json['voucher_id'] as num?)?.toInt(),
      ledgerId: (json['ledger_id'] as num?)?.toInt(),
      amount: (json['amount'] as num?)?.toDouble(),
      type: $enumDecode(_$EntryTypeEnumMap, json['type']),
      narration: json['narration'] as String?,
    );

Map<String, dynamic> _$VoucherLedgerToJson(VoucherLedger instance) =>
    <String, dynamic>{
      'detail_id': instance.detailId,
      'voucher_id': instance.voucherId,
      'ledger_id': instance.ledgerId,
      'amount': instance.amount,
      'type': _$EntryTypeEnumMap[instance.type]!,
      'narration': instance.narration,
    };

const _$EntryTypeEnumMap = {EntryType.debit: 'Dr', EntryType.credit: 'Cr'};
