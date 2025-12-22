// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_salary_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeSalaryDetail _$EmployeeSalaryDetailFromJson(
  Map<String, dynamic> json,
) => EmployeeSalaryDetail(
  salaryId: (json['salary_id'] as num?)?.toInt(),
  employeeId: (json['employee_id'] as num?)?.toInt(),
  basicPay: (json['basic_pay'] as num?)?.toDouble(),
  allowanceDa: (json['allowance_da'] as num?)?.toDouble(),
  allowanceTa: (json['allowance_ta'] as num?)?.toDouble(),
  effectiveDate: json['effective_date'] == null
      ? null
      : DateTime.parse(json['effective_date'] as String),
);

Map<String, dynamic> _$EmployeeSalaryDetailToJson(
  EmployeeSalaryDetail instance,
) => <String, dynamic>{
  'salary_id': instance.salaryId,
  'employee_id': instance.employeeId,
  'basic_pay': instance.basicPay,
  'allowance_da': instance.allowanceDa,
  'allowance_ta': instance.allowanceTa,
  'effective_date': instance.effectiveDate?.toIso8601String(),
};
