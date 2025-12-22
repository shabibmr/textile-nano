// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tax_master.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaxMaster _$TaxMasterFromJson(Map<String, dynamic> json) => TaxMaster(
  taxId: (json['tax_id'] as num?)?.toInt(),
  taxName: json['tax_name'] as String?,
  totalRate: (json['total_rate'] as num?)?.toDouble(),
  cgstRate: (json['cgst_rate'] as num?)?.toDouble(),
  sgstRate: (json['sgst_rate'] as num?)?.toDouble(),
  igstRate: (json['igst_rate'] as num?)?.toDouble(),
  effectiveFrom: json['effective_from'] == null
      ? null
      : DateTime.parse(json['effective_from'] as String),
);

Map<String, dynamic> _$TaxMasterToJson(TaxMaster instance) => <String, dynamic>{
  'tax_id': instance.taxId,
  'tax_name': instance.taxName,
  'total_rate': instance.totalRate,
  'cgst_rate': instance.cgstRate,
  'sgst_rate': instance.sgstRate,
  'igst_rate': instance.igstRate,
  'effective_from': instance.effectiveFrom?.toIso8601String(),
};
