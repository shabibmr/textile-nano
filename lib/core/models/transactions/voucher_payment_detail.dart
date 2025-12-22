import 'package:json_annotation/json_annotation.dart';

part 'voucher_payment_detail.g.dart';

enum PaymentMode {
  @JsonValue('Cash')
  cash,
  @JsonValue('Cheque')
  cheque,
  @JsonValue('Bank Transfer')
  bankTransfer,
  @JsonValue('UPI')
  upi,
  @JsonValue('Card')
  card,
}

@JsonSerializable()
class VoucherPaymentDetail {
  @JsonKey(name: 'payment_detail_id')
  final int? paymentDetailId;

  @JsonKey(name: 'voucher_id')
  final int voucherId;

  @JsonKey(name: 'payment_mode')
  final PaymentMode? paymentMode;

  @JsonKey(name: 'bank_name')
  final String? bankName;

  @JsonKey(name: 'instrument_no')
  final String? instrumentNo;

  @JsonKey(name: 'instrument_date')
  final DateTime? instrumentDate;

  const VoucherPaymentDetail({
    this.paymentDetailId,
    required this.voucherId,
    this.paymentMode,
    this.bankName,
    this.instrumentNo,
    this.instrumentDate,
  });

  factory VoucherPaymentDetail.fromJson(Map<String, dynamic> json) =>
      _$VoucherPaymentDetailFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherPaymentDetailToJson(this);

  VoucherPaymentDetail copyWith({
    int? paymentDetailId,
    int? voucherId,
    PaymentMode? paymentMode,
    String? bankName,
    String? instrumentNo,
    DateTime? instrumentDate,
  }) {
    return VoucherPaymentDetail(
      paymentDetailId: paymentDetailId ?? this.paymentDetailId,
      voucherId: voucherId ?? this.voucherId,
      paymentMode: paymentMode ?? this.paymentMode,
      bankName: bankName ?? this.bankName,
      instrumentNo: instrumentNo ?? this.instrumentNo,
      instrumentDate: instrumentDate ?? this.instrumentDate,
    );
  }
}
