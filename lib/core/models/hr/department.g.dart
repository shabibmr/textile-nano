// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'department.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Department _$DepartmentFromJson(Map<String, dynamic> json) => Department(
  deptId: (json['dept_id'] as num?)?.toInt(),
  deptName: json['dept_name'] as String,
  headEmployeeId: (json['head_employee_id'] as num?)?.toInt(),
);

Map<String, dynamic> _$DepartmentToJson(Department instance) =>
    <String, dynamic>{
      'dept_id': instance.deptId,
      'dept_name': instance.deptName,
      'head_employee_id': instance.headEmployeeId,
    };
