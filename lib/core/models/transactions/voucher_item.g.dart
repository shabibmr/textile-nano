// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoucherItem _$VoucherItemFromJson(Map<String, dynamic> json) => VoucherItem(
  detailId: (json['detail_id'] as num?)?.toInt(),
  voucherId: (json['voucher_id'] as num?)?.toInt(),
  itemId: (json['item_id'] as num?)?.toInt(),
  batchId: (json['batch_id'] as num?)?.toInt(),
  godownId: (json['godown_id'] as num?)?.toInt(),
  description: json['description'] as String?,
  uomId: (json['uom_id'] as num?)?.toInt(),
  quantity: (json['quantity'] as num?)?.toDouble(),
  rate: (json['rate'] as num?)?.toDouble(),
  discountPercent: (json['discount_percent'] as num?)?.toDouble(),
  discountAmount: (json['discount_amount'] as num?)?.toDouble(),
  taxId: (json['tax_id'] as num?)?.toInt(),
  taxPercent: (json['tax_percent'] as num?)?.toDouble(),
  taxAmount: (json['tax_amount'] as num?)?.toDouble(),
  netAmount: (json['net_amount'] as num?)?.toDouble(),
);

Map<String, dynamic> _$VoucherItemToJson(VoucherItem instance) =>
    <String, dynamic>{
      'detail_id': instance.detailId,
      'voucher_id': instance.voucherId,
      'item_id': instance.itemId,
      'batch_id': instance.batchId,
      'godown_id': instance.godownId,
      'description': instance.description,
      'uom_id': instance.uomId,
      'quantity': instance.quantity,
      'rate': instance.rate,
      'discount_percent': instance.discountPercent,
      'discount_amount': instance.discountAmount,
      'tax_id': instance.taxId,
      'tax_percent': instance.taxPercent,
      'tax_amount': instance.taxAmount,
      'net_amount': instance.netAmount,
    };
