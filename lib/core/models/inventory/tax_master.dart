import 'package:json_annotation/json_annotation.dart';

part 'tax_master.g.dart';

@JsonSerializable()
class TaxMaster {
  @JsonKey(name: 'tax_id')
  final int? taxId;

  @JsonKey(name: 'tax_name')
  final String? taxName;

  @JsonKey(name: 'total_rate')
  final double? totalRate;

  @JsonKey(name: 'cgst_rate')
  final double? cgstRate;

  @JsonKey(name: 'sgst_rate')
  final double? sgstRate;

  @JsonKey(name: 'igst_rate')
  final double? igstRate;

  @JsonKey(name: 'effective_from')
  final DateTime? effectiveFrom;

  const TaxMaster({
    this.taxId,
    this.taxName,
    this.totalRate,
    this.cgstRate,
    this.sgstRate,
    this.igstRate,
    this.effectiveFrom,
  });

  factory TaxMaster.fromJson(Map<String, dynamic> json) =>
      _$TaxMasterFromJson(json);

  Map<String, dynamic> toJson() => _$TaxMasterToJson(this);

  TaxMaster copyWith({
    int? taxId,
    String? taxName,
    double? totalRate,
    double? cgstRate,
    double? sgstRate,
    double? igstRate,
    DateTime? effectiveFrom,
  }) {
    return TaxMaster(
      taxId: taxId ?? this.taxId,
      taxName: taxName ?? this.taxName,
      totalRate: totalRate ?? this.totalRate,
      cgstRate: cgstRate ?? this.cgstRate,
      sgstRate: sgstRate ?? this.sgstRate,
      igstRate: igstRate ?? this.igstRate,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    );
  }
}
