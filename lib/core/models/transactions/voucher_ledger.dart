import 'package:json_annotation/json_annotation.dart';

part 'voucher_ledger.g.dart';

enum EntryType {
  @JsonValue('Dr')
  debit,
  @JsonValue('Cr')
  credit,
}

@JsonSerializable()
class VoucherLedger {
  @JsonKey(name: 'detail_id')
  final int? detailId;

  @JsonKey(name: 'voucher_id')
  final int? voucherId;

  @JsonKey(name: 'ledger_id')
  final int? ledgerId;

  @JsonKey(name: 'amount')
  final double? amount;

  @JsonKey(name: 'type')
  final EntryType type;

  @JsonKey(name: 'narration')
  final String? narration;

  const VoucherLedger({
    this.detailId,
    this.voucherId,
    this.ledgerId,
    this.amount,
    required this.type,
    this.narration,
  });

  factory VoucherLedger.fromJson(Map<String, dynamic> json) =>
      _$VoucherLedgerFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherLedgerToJson(this);

  VoucherLedger copyWith({
    int? detailId,
    int? voucherId,
    int? ledgerId,
    double? amount,
    EntryType? type,
    String? narration,
  }) {
    return VoucherLedger(
      detailId: detailId ?? this.detailId,
      voucherId: voucherId ?? this.voucherId,
      ledgerId: ledgerId ?? this.ledgerId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      narration: narration ?? this.narration,
    );
  }
}
