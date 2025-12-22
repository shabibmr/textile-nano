// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tax_master.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaxMaster _$TaxMasterFromJson(Map<String, dynamic> json) => TaxMaster(
  taxId: (json['tax_id'] as num?)?.toInt(),
  taxName: json['tax_name'] as String?,
  taxType: json['tax_type'] as String?,
  taxRate: (json['tax_rate'] as num?)?.toDouble(),
  cgstRate: (json['cgst_rate'] as num?)?.toDouble(),
  sgstRate: (json['sgst_rate'] as num?)?.toDouble(),
  igstRate: (json['igst_rate'] as num?)?.toDouble(),
  cessRate: (json['cess_rate'] as num?)?.toDouble(),
  isActive: json['is_active'] as bool? ?? true,
  effectiveFrom: json['effective_from'] == null
      ? null
      : DateTime.parse(json['effective_from'] as String),
);

Map<String, dynamic> _$TaxMasterToJson(TaxMaster instance) => <String, dynamic>{
  'tax_id': instance.taxId,
  'tax_name': instance.taxName,
  'tax_type': instance.taxType,
  'tax_rate': instance.taxRate,
  'cgst_rate': instance.cgstRate,
  'sgst_rate': instance.sgstRate,
  'igst_rate': instance.igstRate,
  'cess_rate': instance.cessRate,
  'is_active': instance.isActive,
  'effective_from': instance.effectiveFrom?.toIso8601String(),
};
