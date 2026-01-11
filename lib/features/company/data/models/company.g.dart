// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Company _$CompanyFromJson(Map<String, dynamic> json) => Company(
  companyId: (json['company_id'] as num?)?.toInt(),
  companyName: json['company_name'] as String?,
  legalName: json['legal_name'] as String?,
  address: json['address'] as String?,
  gstin: json['gstin'] as String?,
  pan: json['pan'] as String?,
  logo: json['logo'] as String?,
  fiscalYearStart: json['fiscal_year_start'] as String?,
  baseCurrency: json['base_currency'] as String?,
  isActive: json['is_active'] as bool?,
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$CompanyToJson(Company instance) => <String, dynamic>{
  'company_id': instance.companyId,
  'company_name': instance.companyName,
  'legal_name': instance.legalName,
  'address': instance.address,
  'gstin': instance.gstin,
  'pan': instance.pan,
  'logo': instance.logo,
  'fiscal_year_start': instance.fiscalYearStart,
  'base_currency': instance.baseCurrency,
  'is_active': instance.isActive,
  'created_at': instance.createdAt,
};
