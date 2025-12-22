import 'package:json_annotation/json_annotation.dart';

part 'department.g.dart';

@JsonSerializable()
class Department {
  @JsonKey(name: 'dept_id')
  final int? deptId;

  @JsonKey(name: 'dept_name')
  final String deptName;

  @JsonKey(name: 'head_employee_id')
  final int? headEmployeeId;

  const Department({
    this.deptId,
    required this.deptName,
    this.headEmployeeId,
  });

  factory Department.fromJson(Map<String, dynamic> json) =>
      _$DepartmentFromJson(json);

  Map<String, dynamic> toJson() => _$DepartmentToJson(this);

  Department copyWith({
    int? deptId,
    String? deptName,
    int? headEmployeeId,
  }) {
    return Department(
      deptId: deptId ?? this.deptId,
      deptName: deptName ?? this.deptName,
      headEmployeeId: headEmployeeId ?? this.headEmployeeId,
    );
  }
}
