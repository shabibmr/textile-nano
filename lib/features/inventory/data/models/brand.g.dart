// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Brand _$BrandFromJson(Map<String, dynamic> json) => Brand(
  brandId: (json['brand_id'] as num?)?.toInt(),
  brandName: json['brand_name'] as String?,
  manufacturer: json['manufacturer'] as String?,
);

Map<String, dynamic> _$BrandToJson(Brand instance) => <String, dynamic>{
  'brand_id': instance.brandId,
  'brand_name': instance.brandName,
  'manufacturer': instance.manufacturer,
};
