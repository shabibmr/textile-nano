// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayrollTransaction _$PayrollTransactionFromJson(Map<String, dynamic> json) =>
    PayrollTransaction(
      payrollId: (json['payroll_id'] as num?)?.toInt(),
      employeeId: (json['employee_id'] as num).toInt(),
      monthYear: json['month_year'] as String?,
      generationDate: json['generation_date'] == null
          ? null
          : DateTime.parse(json['generation_date'] as String),
      basicPay: (json['basic_pay'] as num?)?.toDouble(),
      hra: (json['hra'] as num?)?.toDouble(),
      allowances: (json['allowances'] as num?)?.toDouble(),
      overtimeAmount: (json['overtime_amount'] as num?)?.toDouble(),
      pfDeduction: (json['pf_deduction'] as num?)?.toDouble(),
      taxDeduction: (json['tax_deduction'] as num?)?.toDouble(),
      loanDeduction: (json['loan_deduction'] as num?)?.toDouble(),
      netPayable: (json['net_payable'] as num?)?.toDouble(),
      paymentStatus:
          $enumDecodeNullable(_$PaymentStatusEnumMap, json['payment_status']) ??
          PaymentStatus.pending,
    );

Map<String, dynamic> _$PayrollTransactionToJson(PayrollTransaction instance) =>
    <String, dynamic>{
      'payroll_id': instance.payrollId,
      'employee_id': instance.employeeId,
      'month_year': instance.monthYear,
      'generation_date': instance.generationDate?.toIso8601String(),
      'basic_pay': instance.basicPay,
      'hra': instance.hra,
      'allowances': instance.allowances,
      'overtime_amount': instance.overtimeAmount,
      'pf_deduction': instance.pfDeduction,
      'tax_deduction': instance.taxDeduction,
      'loan_deduction': instance.loanDeduction,
      'net_payable': instance.netPayable,
      'payment_status': _$PaymentStatusEnumMap[instance.paymentStatus]!,
    };

const _$PaymentStatusEnumMap = {
  PaymentStatus.pending: 'Pending',
  PaymentStatus.paid: 'Paid',
};
