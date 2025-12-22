// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Voucher _$VoucherFromJson(Map<String, dynamic> json) => Voucher(
  voucherId: (json['voucher_id'] as num?)?.toInt(),
  voucherTypeId: (json['voucher_type_id'] as num).toInt(),
  fiscalYearId: (json['fiscal_year_id'] as num).toInt(),
  voucherNo: json['voucher_no'] as String,
  voucherDate: DateTime.parse(json['voucher_date'] as String),
  ledgerId: (json['ledger_id'] as num?)?.toInt(),
  contactId: (json['contact_id'] as num?)?.toInt(),
  godownId: (json['godown_id'] as num?)?.toInt(),
  projectId: (json['project_id'] as num?)?.toInt(),
  costCenterId: (json['cost_center_id'] as num?)?.toInt(),
  currency: json['currency'] as String? ?? 'INR',
  currencyConvRate: (json['currency_conv_rate'] as num?)?.toDouble() ?? 1.0000,
  subtotal: (json['subtotal'] as num?)?.toDouble(),
  discountAmount: (json['discount_amount'] as num?)?.toDouble(),
  taxAmount: (json['tax_amount'] as num?)?.toDouble(),
  roundOff: (json['round_off'] as num?)?.toDouble(),
  grandTotal: (json['grand_total'] as num?)?.toDouble(),
  status:
      $enumDecodeNullable(_$VoucherStatusEnumMap, json['status']) ??
      VoucherStatus.draft,
  narration: json['narration'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  createdBy: (json['created_by'] as num?)?.toInt(),
  modifiedAt: json['modified_at'] == null
      ? null
      : DateTime.parse(json['modified_at'] as String),
  modifiedBy: (json['modified_by'] as num?)?.toInt(),
);

Map<String, dynamic> _$VoucherToJson(Voucher instance) => <String, dynamic>{
  'voucher_id': instance.voucherId,
  'voucher_type_id': instance.voucherTypeId,
  'fiscal_year_id': instance.fiscalYearId,
  'voucher_no': instance.voucherNo,
  'voucher_date': instance.voucherDate.toIso8601String(),
  'ledger_id': instance.ledgerId,
  'contact_id': instance.contactId,
  'godown_id': instance.godownId,
  'project_id': instance.projectId,
  'cost_center_id': instance.costCenterId,
  'currency': instance.currency,
  'currency_conv_rate': instance.currencyConvRate,
  'subtotal': instance.subtotal,
  'discount_amount': instance.discountAmount,
  'tax_amount': instance.taxAmount,
  'round_off': instance.roundOff,
  'grand_total': instance.grandTotal,
  'status': _$VoucherStatusEnumMap[instance.status]!,
  'narration': instance.narration,
  'created_at': instance.createdAt?.toIso8601String(),
  'created_by': instance.createdBy,
  'modified_at': instance.modifiedAt?.toIso8601String(),
  'modified_by': instance.modifiedBy,
};

const _$VoucherStatusEnumMap = {
  VoucherStatus.draft: 'Draft',
  VoucherStatus.approved: 'Approved',
  VoucherStatus.cancelled: 'Cancelled',
};
