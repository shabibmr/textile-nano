import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/department.dart';

part 'department_model.g.dart';

@JsonSerializable()
class DepartmentModel extends Department {
  const DepartmentModel({
    required super.id,
    required super.name,
    super.headEmployeeId,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      _$DepartmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$DepartmentModelToJson(this);

  // Map from backend fields
  factory DepartmentModel.fromBackendJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['deptId'] as int,
      name: json['deptName'] as String,
      headEmployeeId: json['headEmployeeId'] as int?,
    );
  }

  Map<String, dynamic> toBackendJson() {
    return {
      if (id != 0) 'deptId': id,
      'deptName': name,
      'headEmployeeId': headEmployeeId,
    };
  }
}
