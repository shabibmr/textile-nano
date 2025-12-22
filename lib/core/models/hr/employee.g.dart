// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Employee _$EmployeeFromJson(Map<String, dynamic> json) => Employee(
  employeeId: (json['employee_id'] as num?)?.toInt(),
  userId: (json['user_id'] as num?)?.toInt(),
  designationId: (json['designation_id'] as num?)?.toInt(),
  departmentId: (json['department_id'] as num?)?.toInt(),
  firstName: json['first_name'] as String?,
  lastName: json['last_name'] as String?,
  employeeCode: json['employee_code'] as String?,
  dateOfJoining: json['date_of_joining'] == null
      ? null
      : DateTime.parse(json['date_of_joining'] as String),
  contactDetails: json['contact_details'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$EmployeeToJson(Employee instance) => <String, dynamic>{
  'employee_id': instance.employeeId,
  'user_id': instance.userId,
  'designation_id': instance.designationId,
  'department_id': instance.departmentId,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'employee_code': instance.employeeCode,
  'date_of_joining': instance.dateOfJoining?.toIso8601String(),
  'contact_details': instance.contactDetails,
  'created_at': instance.createdAt?.toIso8601String(),
  'is_active': instance.isActive,
};
