import 'package:json_annotation/json_annotation.dart';

part 'voucher_shipping_detail.g.dart';

@JsonSerializable()
class VoucherShippingDetail {
  @JsonKey(name: 'shipping_id')
  final int? shippingId;

  @JsonKey(name: 'voucher_id')
  final int voucherId;

  @JsonKey(name: 'transporter_name')
  final String? transporterName;

  @JsonKey(name: 'vehicle_no')
  final String? vehicleNo;

  @JsonKey(name: 'lr_no')
  final String? lrNo;

  @JsonKey(name: 'lr_date')
  final DateTime? lrDate;

  @JsonKey(name: 'destination_distance')
  final double? destinationDistance;

  @JsonKey(name: 'packed_by')
  final int? packedBy;

  @JsonKey(name: 'checked_by')
  final int? checkedBy;

  const VoucherShippingDetail({
    this.shippingId,
    required this.voucherId,
    this.transporterName,
    this.vehicleNo,
    this.lrNo,
    this.lrDate,
    this.destinationDistance,
    this.packedBy,
    this.checkedBy,
  });

  factory VoucherShippingDetail.fromJson(Map<String, dynamic> json) =>
      _$VoucherShippingDetailFromJson(json);

  Map<String, dynamic> toJson() => _$VoucherShippingDetailToJson(this);

  VoucherShippingDetail copyWith({
    int? shippingId,
    int? voucherId,
    String? transporterName,
    String? vehicleNo,
    String? lrNo,
    DateTime? lrDate,
    double? destinationDistance,
    int? packedBy,
    int? checkedBy,
  }) {
    return VoucherShippingDetail(
      shippingId: shippingId ?? this.shippingId,
      voucherId: voucherId ?? this.voucherId,
      transporterName: transporterName ?? this.transporterName,
      vehicleNo: vehicleNo ?? this.vehicleNo,
      lrNo: lrNo ?? this.lrNo,
      lrDate: lrDate ?? this.lrDate,
      destinationDistance: destinationDistance ?? this.destinationDistance,
      packedBy: packedBy ?? this.packedBy,
      checkedBy: checkedBy ?? this.checkedBy,
    );
  }
}
