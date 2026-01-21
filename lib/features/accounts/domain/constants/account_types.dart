/// Account Types matching backend definitions
enum AccountType { asset, liability, equity, income, expense }

extension AccountTypeExtension on AccountType {
  String get name {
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

  /// Returns the enum value from a string (case insensitive)
  static AccountType fromString(String value) {
    return AccountType.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == value.toLowerCase(),
      orElse: () => AccountType.asset, // Default fallback
    );
  }
}
