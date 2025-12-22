import 'package:json_annotation/json_annotation.dart';

part 'employee.g.dart';

@JsonSerializable()
class Employee {
  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'user_id')
  final int? userId;

  @JsonKey(name: 'designation_id')
  final int? designationId;

  @JsonKey(name: 'department_id')
  final int? departmentId;

  @JsonKey(name: 'first_name')
  final String? firstName;

  @JsonKey(name: 'last_name')
  final String? lastName;

  @JsonKey(name: 'employee_code')
  final String? employeeCode;

  @JsonKey(name: 'date_of_joining')
  final DateTime? dateOfJoining;

  @JsonKey(name: 'contact_details')
  final String? contactDetails;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const Employee({
    this.employeeId,
    this.userId,
    this.designationId,
    this.departmentId,
    this.firstName,
    this.lastName,
    this.employeeCode,
    this.dateOfJoining,
    this.contactDetails,
    this.createdAt,
    this.isActive = true,
  });

  factory Employee.fromJson(Map<String, dynamic> json) =>
      _$EmployeeFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeToJson(this);

  Employee copyWith({
    int? employeeId,
    int? userId,
    int? designationId,
    int? departmentId,
    String? firstName,
    String? lastName,
    String? employeeCode,
    DateTime? dateOfJoining,
    String? contactDetails,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Employee(
      employeeId: employeeId ?? this.employeeId,
      userId: userId ?? this.userId,
      designationId: designationId ?? this.designationId,
      departmentId: departmentId ?? this.departmentId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      employeeCode: employeeCode ?? this.employeeCode,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      contactDetails: contactDetails ?? this.contactDetails,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
