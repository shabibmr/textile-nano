import 'package:json_annotation/json_annotation.dart';

part 'tax_master.g.dart';

@JsonSerializable()
class TaxMaster {
  @JsonKey(name: 'tax_id')
  final int? taxId;

  @JsonKey(name: 'tax_name')
  final String? taxName;

  @JsonKey(name: 'tax_type')
  final String? taxType;

  @JsonKey(name: 'tax_rate')
  final double? taxRate;

  @JsonKey(name: 'cgst_rate')
  final double? cgstRate;

  @JsonKey(name: 'sgst_rate')
  final double? sgstRate;

  @JsonKey(name: 'igst_rate')
  final double? igstRate;

  @JsonKey(name: 'cess_rate')
  final double? cessRate;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'effective_from')
  final DateTime? effectiveFrom;

  const TaxMaster({
    this.taxId,
    this.taxName,
    this.taxType,
    this.taxRate,
    this.cgstRate,
    this.sgstRate,
    this.igstRate,
    this.cessRate,
    this.isActive = true,
    this.effectiveFrom,
  });

  factory TaxMaster.fromJson(Map<String, dynamic> json) =>
      _$TaxMasterFromJson(json);

  Map<String, dynamic> toJson() => _$TaxMasterToJson(this);

  TaxMaster copyWith({
    int? taxId,
    String? taxName,
    String? taxType,
    double? taxRate,
    double? cgstRate,
    double? sgstRate,
    double? igstRate,
    double? cessRate,
    bool? isActive,
    DateTime? effectiveFrom,
  }) {
    return TaxMaster(
      taxId: taxId ?? this.taxId,
      taxName: taxName ?? this.taxName,
      taxType: taxType ?? this.taxType,
      taxRate: taxRate ?? this.taxRate,
      cgstRate: cgstRate ?? this.cgstRate,
      sgstRate: sgstRate ?? this.sgstRate,
      igstRate: igstRate ?? this.igstRate,
      cessRate: cessRate ?? this.cessRate,
      isActive: isActive ?? this.isActive,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    );
  }
}
