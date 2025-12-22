import 'package:json_annotation/json_annotation.dart';

part 'voucher.g.dart';

enum VoucherStatus {
  @JsonValue('Draft')
  draft,
  @JsonValue('Approved')
  approved,
  @JsonValue('Cancelled')
  cancelled,
}

@JsonSerializable()
class Voucher {
  @JsonKey(name: 'voucher_id')
  final int? voucherId;

  @JsonKey(name: 'voucher_type_id')
  final int voucherTypeId;

  @JsonKey(name: 'fiscal_year_id')
  final int fiscalYearId;

  @JsonKey(name: 'voucher_no')
  final String voucherNo;

  @JsonKey(name: 'voucher_date')
  final DateTime voucherDate;

  @JsonKey(name: 'ledger_id')
  final int? ledgerId;

  @JsonKey(name: 'contact_id')
  final int? contactId;

  @JsonKey(name: 'godown_id')
  final int? godownId;

  @JsonKey(name: 'project_id')
  final int? projectId;

  @JsonKey(name: 'cost_center_id')
  final int? costCenterId;

  @JsonKey(name: 'currency')
  final String currency;

  @JsonKey(name: 'currency_conv_rate')
  final double currencyConvRate;

  @JsonKey(name: 'subtotal')
  final double? subtotal;

  @JsonKey(name: 'discount_amount')
  final double? discountAmount;

  @JsonKey(name: 'tax_amount')
  final double? taxAmount;

  @JsonKey(name: 'round_off')
  final double? roundOff;

  @JsonKey(name: 'grand_total')
  final double? grandTotal;

  @JsonKey(name: 'status')
  final VoucherStatus status;

  @JsonKey(name: 'narration')
  final String? narration;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'created_by')
  final int? createdBy;

  @JsonKey(name: 'modified_at')
  final DateTime? modifiedAt;

  @JsonKey(name: 'modified_by')
  final int? modifiedBy;

  const Voucher({
    this.voucherId,
    required this.voucherTypeId,
    required this.fiscalYearId,
    required this.voucherNo,
    required this.voucherDate,
    this.ledgerId,
    this.contactId,
    this.godownId,
    this.projectId,
    this.costCenterId,
    this.currency = 'INR',
    this.currencyConvRate = 1.0000,
    this.subtotal,
    this.discountAmount,
    this.taxAmount,
    this.roundOff,
    this.grandTotal,
    this.status = VoucherStatus.draft,
    this.narration,
    this.createdAt,
    this.createdBy,
    this.modifiedAt,
    this.modifiedBy,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) =>
      _$VoucherFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherToJson(this);

  Voucher copyWith({
    int? voucherId,
    int? voucherTypeId,
    int? fiscalYearId,
    String? voucherNo,
    DateTime? voucherDate,
    int? ledgerId,
    int? contactId,
    int? godownId,
    int? projectId,
    int? costCenterId,
    String? currency,
    double? currencyConvRate,
    double? subtotal,
    double? discountAmount,
    double? taxAmount,
    double? roundOff,
    double? grandTotal,
    VoucherStatus? status,
    String? narration,
    DateTime? createdAt,
    int? createdBy,
    DateTime? modifiedAt,
    int? modifiedBy,
  }) {
    return Voucher(
      voucherId: voucherId ?? this.voucherId,
      voucherTypeId: voucherTypeId ?? this.voucherTypeId,
      fiscalYearId: fiscalYearId ?? this.fiscalYearId,
      voucherNo: voucherNo ?? this.voucherNo,
      voucherDate: voucherDate ?? this.voucherDate,
      ledgerId: ledgerId ?? this.ledgerId,
      contactId: contactId ?? this.contactId,
      godownId: godownId ?? this.godownId,
      projectId: projectId ?? this.projectId,
      costCenterId: costCenterId ?? this.costCenterId,
      currency: currency ?? this.currency,
      currencyConvRate: currencyConvRate ?? this.currencyConvRate,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      roundOff: roundOff ?? this.roundOff,
      grandTotal: grandTotal ?? this.grandTotal,
      status: status ?? this.status,
      narration: narration ?? this.narration,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      modifiedBy: modifiedBy ?? this.modifiedBy,
    );
  }
}
