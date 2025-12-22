// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_payment_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoucherPaymentDetail _$VoucherPaymentDetailFromJson(
  Map<String, dynamic> json,
) => VoucherPaymentDetail(
  paymentDetailId: (json['payment_detail_id'] as num?)?.toInt(),
  voucherId: (json['voucher_id'] as num).toInt(),
  paymentMode: $enumDecodeNullable(_$PaymentModeEnumMap, json['payment_mode']),
  bankName: json['bank_name'] as String?,
  instrumentNo: json['instrument_no'] as String?,
  instrumentDate: json['instrument_date'] == null
      ? null
      : DateTime.parse(json['instrument_date'] as String),
);

Map<String, dynamic> _$VoucherPaymentDetailToJson(
  VoucherPaymentDetail instance,
) => <String, dynamic>{
  'payment_detail_id': instance.paymentDetailId,
  'voucher_id': instance.voucherId,
  'payment_mode': _$PaymentModeEnumMap[instance.paymentMode],
  'bank_name': instance.bankName,
  'instrument_no': instance.instrumentNo,
  'instrument_date': instance.instrumentDate?.toIso8601String(),
};

const _$PaymentModeEnumMap = {
  PaymentMode.cash: 'Cash',
  PaymentMode.cheque: 'Cheque',
  PaymentMode.bankTransfer: 'Bank Transfer',
  PaymentMode.upi: 'UPI',
  PaymentMode.card: 'Card',
};
