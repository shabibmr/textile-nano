import 'package:json_annotation/json_annotation.dart';

part 'voucher_item.g.dart';

@JsonSerializable()
class VoucherItem {
  @JsonKey(name: 'detail_id')
  final int? detailId;

  @JsonKey(name: 'voucher_id')
  final int? voucherId;

  @JsonKey(name: 'item_id')
  final int? itemId;

  @JsonKey(name: 'batch_id')
  final int? batchId;

  @JsonKey(name: 'godown_id')
  final int? godownId;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'uom_id')
  final int? uomId;

  @JsonKey(name: 'quantity')
  final double? quantity;

  @JsonKey(name: 'rate')
  final double? rate;

  @JsonKey(name: 'discount_percent')
  final double? discountPercent;

  @JsonKey(name: 'discount_amount')
  final double? discountAmount;

  @JsonKey(name: 'tax_id')
  final int? taxId;

  @JsonKey(name: 'tax_percent')
  final double? taxPercent;

  @JsonKey(name: 'tax_amount')
  final double? taxAmount;

  @JsonKey(name: 'net_amount')
  final double? netAmount;

  const VoucherItem({
    this.detailId,
    this.voucherId,
    this.itemId,
    this.batchId,
    this.godownId,
    this.description,
    this.uomId,
    this.quantity,
    this.rate,
    this.discountPercent,
    this.discountAmount,
    this.taxId,
    this.taxPercent,
    this.taxAmount,
    this.netAmount,
  });

  factory VoucherItem.fromJson(Map<String, dynamic> json) =>
      _$VoucherItemFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherItemToJson(this);

  VoucherItem copyWith({
    int? detailId,
    int? voucherId,
    int? itemId,
    int? batchId,
    int? godownId,
    String? description,
    int? uomId,
    double? quantity,
    double? rate,
    double? discountPercent,
    double? discountAmount,
    int? taxId,
    double? taxPercent,
    double? taxAmount,
    double? netAmount,
  }) {
    return VoucherItem(
      detailId: detailId ?? this.detailId,
      voucherId: voucherId ?? this.voucherId,
      itemId: itemId ?? this.itemId,
      batchId: batchId ?? this.batchId,
      godownId: godownId ?? this.godownId,
      description: description ?? this.description,
      uomId: uomId ?? this.uomId,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      discountPercent: discountPercent ?? this.discountPercent,
      discountAmount: discountAmount ?? this.discountAmount,
      taxId: taxId ?? this.taxId,
      taxPercent: taxPercent ?? this.taxPercent,
      taxAmount: taxAmount ?? this.taxAmount,
      netAmount: netAmount ?? this.netAmount,
    );
  }
}
