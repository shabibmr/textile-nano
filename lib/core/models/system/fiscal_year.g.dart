// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fiscal_year.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FiscalYear _$FiscalYearFromJson(Map<String, dynamic> json) => FiscalYear(
  fiscalYearId: (json['fiscal_year_id'] as num?)?.toInt(),
  yearName: json['year_name'] as String,
  startDate: DateTime.parse(json['start_date'] as String),
  endDate: DateTime.parse(json['end_date'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$FiscalYearToJson(FiscalYear instance) =>
    <String, dynamic>{
      'fiscal_year_id': instance.fiscalYearId,
      'year_name': instance.yearName,
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate.toIso8601String(),
      'is_active': instance.isActive,
    };
