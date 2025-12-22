import 'package:json_annotation/json_annotation.dart';

part 'payroll_transaction.g.dart';

enum PaymentStatus {
  @JsonValue('Pending')
  pending,
  @JsonValue('Paid')
  paid,
}

@JsonSerializable()
class PayrollTransaction {
  @JsonKey(name: 'payroll_id')
  final int? payrollId;

  @JsonKey(name: 'employee_id')
  final int employeeId;

  @JsonKey(name: 'month_year')
  final String? monthYear;

  @JsonKey(name: 'generation_date')
  final DateTime? generationDate;

  @JsonKey(name: 'basic_pay')
  final double? basicPay;

  @JsonKey(name: 'hra')
  final double? hra;

  @JsonKey(name: 'allowances')
  final double? allowances;

  @JsonKey(name: 'overtime_amount')
  final double? overtimeAmount;

  @JsonKey(name: 'pf_deduction')
  final double? pfDeduction;

  @JsonKey(name: 'tax_deduction')
  final double? taxDeduction;

  @JsonKey(name: 'loan_deduction')
  final double? loanDeduction;

  @JsonKey(name: 'net_payable')
  final double? netPayable;

  @JsonKey(name: 'payment_status')
  final PaymentStatus paymentStatus;

  const PayrollTransaction({
    this.payrollId,
    required this.employeeId,
    this.monthYear,
    this.generationDate,
    this.basicPay,
    this.hra,
    this.allowances,
    this.overtimeAmount,
    this.pfDeduction,
    this.taxDeduction,
    this.loanDeduction,
    this.netPayable,
    this.paymentStatus = PaymentStatus.pending,
  });

  factory PayrollTransaction.fromJson(Map<String, dynamic> json) =>
      _$PayrollTransactionFromJson(json);

  Map<String, dynamic> toJson() => _$PayrollTransactionToJson(this);

  PayrollTransaction copyWith({
    int? payrollId,
    int? employeeId,
    String? monthYear,
    DateTime? generationDate,
    double? basicPay,
    double? hra,
    double? allowances,
    double? overtimeAmount,
    double? pfDeduction,
    double? taxDeduction,
    double? loanDeduction,
    double? netPayable,
    PaymentStatus? paymentStatus,
  }) {
    return PayrollTransaction(
      payrollId: payrollId ?? this.payrollId,
      employeeId: employeeId ?? this.employeeId,
      monthYear: monthYear ?? this.monthYear,
      generationDate: generationDate ?? this.generationDate,
      basicPay: basicPay ?? this.basicPay,
      hra: hra ?? this.hra,
      allowances: allowances ?? this.allowances,
      overtimeAmount: overtimeAmount ?? this.overtimeAmount,
      pfDeduction: pfDeduction ?? this.pfDeduction,
      taxDeduction: taxDeduction ?? this.taxDeduction,
      loanDeduction: loanDeduction ?? this.loanDeduction,
      netPayable: netPayable ?? this.netPayable,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }
}
