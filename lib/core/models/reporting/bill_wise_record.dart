import 'package:json_annotation/json_annotation.dart';

part 'bill_wise_record.g.dart';

@JsonSerializable()
class BillWiseRecord {
  @JsonKey(name: 'record_id')
  final int? recordId;

  @JsonKey(name: 'voucher_id')
  final int? voucherId;

  @JsonKey(name: 'ref_voucher_no')
  final String? refVoucherNo;

  @JsonKey(name: 'ref_voucher_date')
  final DateTime? refVoucherDate;

  @JsonKey(name: 'amount')
  final double? amount;

  @JsonKey(name: 'due_date')
  final DateTime? dueDate;

  const BillWiseRecord({
    this.recordId,
    this.voucherId,
    this.refVoucherNo,
    this.refVoucherDate,
    this.amount,
    this.dueDate,
  });

  factory BillWiseRecord.fromJson(Map<String, dynamic> json) =>
      _$BillWiseRecordFromJson(json);

  Map<String, dynamic> toJson() => _$BillWiseRecordToJson(this);

  BillWiseRecord copyWith({
    int? recordId,
    int? voucherId,
    String? refVoucherNo,
    DateTime? refVoucherDate,
    double? amount,
    DateTime? dueDate,
  }) {
    return BillWiseRecord(
      recordId: recordId ?? this.recordId,
      voucherId: voucherId ?? this.voucherId,
      refVoucherNo: refVoucherNo ?? this.refVoucherNo,
      refVoucherDate: refVoucherDate ?? this.refVoucherDate,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
