import 'package:json_annotation/json_annotation.dart';

part 'employee_salary_detail.g.dart';

@JsonSerializable()
class EmployeeSalaryDetail {
  @JsonKey(name: 'salary_id')
  final int? salaryId;

  @JsonKey(name: 'employee_id')
  final int? employeeId;

  @JsonKey(name: 'basic_pay')
  final double? basicPay;

  @JsonKey(name: 'allowance_da')
  final double? allowanceDa;

  @JsonKey(name: 'allowance_ta')
  final double? allowanceTa;

  @JsonKey(name: 'effective_date')
  final DateTime? effectiveDate;

  const EmployeeSalaryDetail({
    this.salaryId,
    this.employeeId,
    this.basicPay,
    this.allowanceDa,
    this.allowanceTa,
    this.effectiveDate,
  });

  factory EmployeeSalaryDetail.fromJson(Map<String, dynamic> json) =>
      _$EmployeeSalaryDetailFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeSalaryDetailToJson(this);

  EmployeeSalaryDetail copyWith({
    int? salaryId,
    int? employeeId,
    double? basicPay,
    double? allowanceDa,
    double? allowanceTa,
    DateTime? effectiveDate,
  }) {
    return EmployeeSalaryDetail(
      salaryId: salaryId ?? this.salaryId,
      employeeId: employeeId ?? this.employeeId,
      basicPay: basicPay ?? this.basicPay,
      allowanceDa: allowanceDa ?? this.allowanceDa,
      allowanceTa: allowanceTa ?? this.allowanceTa,
      effectiveDate: effectiveDate ?? this.effectiveDate,
    );
  }
}
