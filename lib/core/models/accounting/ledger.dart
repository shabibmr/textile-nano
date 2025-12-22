import 'package:json_annotation/json_annotation.dart';

part 'ledger.g.dart';

enum BalanceType {
  @JsonValue('Dr')
  debit,
  @JsonValue('Cr')
  credit,
}

@JsonSerializable()
class Ledger {
  @JsonKey(name: 'ledger_id')
  final int? ledgerId;

  @JsonKey(name: 'ledger_name')
  final String ledgerName;

  @JsonKey(name: 'group_id')
  final int? groupId;

  @JsonKey(name: 'contact_id')
  final int? contactId;

  @JsonKey(name: 'opening_balance_value')
  final double openingBalanceValue;

  @JsonKey(name: 'opening_balance_type')
  final BalanceType? openingBalanceType;

  @JsonKey(name: 'opening_balance_date')
  final DateTime? openingBalanceDate;

  @JsonKey(name: 'is_bank_account')
  final bool isBankAccount;

  @JsonKey(name: 'is_cash_account')
  final bool isCashAccount;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const Ledger({
    this.ledgerId,
    required this.ledgerName,
    this.groupId,
    this.contactId,
    this.openingBalanceValue = 0.00,
    this.openingBalanceType,
    this.openingBalanceDate,
    this.isBankAccount = false,
    this.isCashAccount = false,
    this.createdAt,
    this.isActive = true,
  });

  factory Ledger.fromJson(Map<String, dynamic> json) => _$LedgerFromJson(json);

  Map<String, dynamic> toJson() => _$LedgerToJson(this);

  Ledger copyWith({
    int? ledgerId,
    String? ledgerName,
    int? groupId,
    int? contactId,
    double? openingBalanceValue,
    BalanceType? openingBalanceType,
    DateTime? openingBalanceDate,
    bool? isBankAccount,
    bool? isCashAccount,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Ledger(
      ledgerId: ledgerId ?? this.ledgerId,
      ledgerName: ledgerName ?? this.ledgerName,
      groupId: groupId ?? this.groupId,
      contactId: contactId ?? this.contactId,
      openingBalanceValue: openingBalanceValue ?? this.openingBalanceValue,
      openingBalanceType: openingBalanceType ?? this.openingBalanceType,
      openingBalanceDate: openingBalanceDate ?? this.openingBalanceDate,
      isBankAccount: isBankAccount ?? this.isBankAccount,
      isCashAccount: isCashAccount ?? this.isCashAccount,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
