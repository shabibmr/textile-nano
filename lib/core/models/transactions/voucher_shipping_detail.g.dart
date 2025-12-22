// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher_shipping_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoucherShippingDetail _$VoucherShippingDetailFromJson(
  Map<String, dynamic> json,
) => VoucherShippingDetail(
  shippingId: (json['shipping_id'] as num?)?.toInt(),
  voucherId: (json['voucher_id'] as num).toInt(),
  transporterName: json['transporter_name'] as String?,
  vehicleNo: json['vehicle_no'] as String?,
  lrNo: json['lr_no'] as String?,
  lrDate: json['lr_date'] == null
      ? null
      : DateTime.parse(json['lr_date'] as String),
  destinationDistance: (json['destination_distance'] as num?)?.toDouble(),
  packedBy: (json['packed_by'] as num?)?.toInt(),
  checkedBy: (json['checked_by'] as num?)?.toInt(),
);

Map<String, dynamic> _$VoucherShippingDetailToJson(
  VoucherShippingDetail instance,
) => <String, dynamic>{
  'shipping_id': instance.shippingId,
  'voucher_id': instance.voucherId,
  'transporter_name': instance.transporterName,
  'vehicle_no': instance.vehicleNo,
  'lr_no': instance.lrNo,
  'lr_date': instance.lrDate?.toIso8601String(),
  'destination_distance': instance.destinationDistance,
  'packed_by': instance.packedBy,
  'checked_by': instance.checkedBy,
};
