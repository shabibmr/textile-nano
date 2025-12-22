import 'package:json_annotation/json_annotation.dart';

part 'stock_ledger.g.dart';

@JsonSerializable()
class StockLedger {
  @JsonKey(name: 'entry_id')
  final int? entryId;

  @JsonKey(name: 'transaction_date')
  final DateTime? transactionDate;

  @JsonKey(name: 'voucher_id')
  final int? voucherId;

  @JsonKey(name: 'voucher_detail_id')
  final int? voucherDetailId;

  @JsonKey(name: 'item_id')
  final int? itemId;

  @JsonKey(name: 'godown_id')
  final int? godownId;

  @JsonKey(name: 'batch_id')
  final int? batchId;

  @JsonKey(name: 'qty_in')
  final double qtyIn;

  @JsonKey(name: 'qty_out')
  final double qtyOut;

  @JsonKey(name: 'rate')
  final double? rate;

  const StockLedger({
    this.entryId,
    this.transactionDate,
    this.voucherId,
    this.voucherDetailId,
    this.itemId,
    this.godownId,
    this.batchId,
    this.qtyIn = 0,
    this.qtyOut = 0,
    this.rate,
  });

  factory StockLedger.fromJson(Map<String, dynamic> json) =>
      _$StockLedgerFromJson(json);

  Map<String, dynamic> toJson() => _$StockLedgerToJson(this);

  StockLedger copyWith({
    int? entryId,
    DateTime? transactionDate,
    int? voucherId,
    int? voucherDetailId,
    int? itemId,
    int? godownId,
    int? batchId,
    double? qtyIn,
    double? qtyOut,
    double? rate,
  }) {
    return StockLedger(
      entryId: entryId ?? this.entryId,
      transactionDate: transactionDate ?? this.transactionDate,
      voucherId: voucherId ?? this.voucherId,
      voucherDetailId: voucherDetailId ?? this.voucherDetailId,
      itemId: itemId ?? this.itemId,
      godownId: godownId ?? this.godownId,
      batchId: batchId ?? this.batchId,
      qtyIn: qtyIn ?? this.qtyIn,
      qtyOut: qtyOut ?? this.qtyOut,
      rate: rate ?? this.rate,
    );
  }
}
