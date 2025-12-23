import '../../domain/entities/account.dart';
import '../../../../core/models/accounting/ledger.dart';

class AccountMapper {
  static Account fromLedger(Ledger ledger) {
    return Account(
      id: ledger.ledgerId?.toString() ?? '',
      name: ledger.ledgerName,
      code: '', // Ledger doesn't have code, mapping to empty
      type: AccountType.asset, // Mapping to Asset by default, needs proper logic
      description: '',
      isActive: ledger.isActive,
      currentBalance: ledger.openingBalanceValue,
    );
  }

  static Ledger toLedger(Account account) {
    return Ledger(
      ledgerId: int.tryParse(account.id),
      ledgerName: account.name,
      openingBalanceValue: account.currentBalance,
      isActive: account.isActive,
    );
  }
}
