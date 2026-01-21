/// Ledger Types matching backend definitions
enum LedgerType { customer, vendor, salary, bank, cash, tax, other }

extension LedgerTypeExtension on LedgerType {
  String get name {
    switch (this) {
      case LedgerType.customer:
        return 'Customer';
      case LedgerType.vendor:
        return 'Vendor';
      case LedgerType.salary:
        return 'Salary';
      case LedgerType.bank:
        return 'Bank';
      case LedgerType.cash:
        return 'Cash';
      case LedgerType.tax:
        return 'Tax';
      case LedgerType.other:
        return 'Other';
    }
  }

  /// Returns the enum value from a string (case insensitive)
  static LedgerType fromString(String value) {
    return LedgerType.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == value.toLowerCase(),
      orElse: () => LedgerType.other, // Default fallback
    );
  }
}
