// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_wise_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BillWiseRecord _$BillWiseRecordFromJson(Map<String, dynamic> json) =>
    BillWiseRecord(
      recordId: (json['record_id'] as num?)?.toInt(),
      voucherId: (json['voucher_id'] as num?)?.toInt(),
      refVoucherNo: json['ref_voucher_no'] as String?,
      refVoucherDate: json['ref_voucher_date'] == null
          ? null
          : DateTime.parse(json['ref_voucher_date'] as String),
      amount: (json['amount'] as num?)?.toDouble(),
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date'] as String),
    );

Map<String, dynamic> _$BillWiseRecordToJson(BillWiseRecord instance) =>
    <String, dynamic>{
      'record_id': instance.recordId,
      'voucher_id': instance.voucherId,
      'ref_voucher_no': instance.refVoucherNo,
      'ref_voucher_date': instance.refVoucherDate?.toIso8601String(),
      'amount': instance.amount,
      'due_date': instance.dueDate?.toIso8601String(),
    };
