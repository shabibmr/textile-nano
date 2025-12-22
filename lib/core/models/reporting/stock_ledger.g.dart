// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_ledger.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockLedger _$StockLedgerFromJson(Map<String, dynamic> json) => StockLedger(
  entryId: (json['entry_id'] as num?)?.toInt(),
  transactionDate: json['transaction_date'] == null
      ? null
      : DateTime.parse(json['transaction_date'] as String),
  voucherId: (json['voucher_id'] as num?)?.toInt(),
  voucherDetailId: (json['voucher_detail_id'] as num?)?.toInt(),
  itemId: (json['item_id'] as num?)?.toInt(),
  godownId: (json['godown_id'] as num?)?.toInt(),
  batchId: (json['batch_id'] as num?)?.toInt(),
  qtyIn: (json['qty_in'] as num?)?.toDouble() ?? 0,
  qtyOut: (json['qty_out'] as num?)?.toDouble() ?? 0,
  rate: (json['rate'] as num?)?.toDouble(),
);

Map<String, dynamic> _$StockLedgerToJson(StockLedger instance) =>
    <String, dynamic>{
      'entry_id': instance.entryId,
      'transaction_date': instance.transactionDate?.toIso8601String(),
      'voucher_id': instance.voucherId,
      'voucher_detail_id': instance.voucherDetailId,
      'item_id': instance.itemId,
      'godown_id': instance.godownId,
      'batch_id': instance.batchId,
      'qty_in': instance.qtyIn,
      'qty_out': instance.qtyOut,
      'rate': instance.rate,
    };
