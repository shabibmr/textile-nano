import 'package:equatable/equatable.dart';

enum AccountType {
  asset,
  liability,
  equity,
  income,
  expense;

  String get displayName {
    switch (this) {
      case AccountType.asset:
        return 'Asset';
      case AccountType.liability:
        return 'Liability';
      case AccountType.equity:
        return 'Equity';
      case AccountType.income:
        return 'Income';
      case AccountType.expense:
        return 'Expense';
    }
  }
}

class Account extends Equatable {
  final String id;
  final String name;
  final String code; // e.g., "1001" for Cash
  final AccountType type;
  final String? parentAccountId; // For sub-accounts
  final String? description;
  final double currentBalance;
  final bool isActive;

  const Account({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    this.parentAccountId,
    this.description,
    this.currentBalance = 0.0,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    type,
    parentAccountId,
    description,
    currentBalance,
    isActive,
  ];
}
