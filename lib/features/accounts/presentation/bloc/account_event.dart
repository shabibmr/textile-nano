part of 'account_bloc.dart';

abstract class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

class LoadAccountsEvent extends AccountEvent {
  const LoadAccountsEvent();
}

class AddAccountEvent extends AccountEvent {
  final Account account;
  const AddAccountEvent(this.account);

  @override
  List<Object?> get props => [account];
}

class UpdateAccountEvent extends AccountEvent {
  final Account account;
  const UpdateAccountEvent(this.account);

  @override
  List<Object?> get props => [account];
}

class DeleteAccountEvent extends AccountEvent {
  final String id;
  const DeleteAccountEvent(this.id);

  @override
  List<Object?> get props => [id];
}
