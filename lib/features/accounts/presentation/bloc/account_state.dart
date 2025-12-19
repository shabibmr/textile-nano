part of 'account_bloc.dart';

abstract class AccountState extends Equatable {
  const AccountState();

  @override
  List<Object?> get props => [];
}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountLoaded extends AccountState {
  final List<Account> accounts;

  const AccountLoaded({required this.accounts});

  @override
  List<Object?> get props => [accounts];

  List<Account> get assets =>
      accounts.where((a) => a.type == AccountType.asset).toList();
  List<Account> get liabilities =>
      accounts.where((a) => a.type == AccountType.liability).toList();
  List<Account> get equity =>
      accounts.where((a) => a.type == AccountType.equity).toList();
  List<Account> get income =>
      accounts.where((a) => a.type == AccountType.income).toList();
  List<Account> get expenses =>
      accounts.where((a) => a.type == AccountType.expense).toList();
}

class AccountError extends AccountState {
  final String message;
  const AccountError(this.message);

  @override
  List<Object?> get props => [message];
}
