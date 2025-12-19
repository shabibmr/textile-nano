import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/account_usecases.dart';

part 'account_event.dart';
part 'account_state.dart';

@injectable
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final GetAccounts getAccounts;
  final CreateAccount createAccount;
  final UpdateAccount updateAccount;
  final DeleteAccount deleteAccount;

  AccountBloc({
    required this.getAccounts,
    required this.createAccount,
    required this.updateAccount,
    required this.deleteAccount,
  }) : super(AccountInitial()) {
    on<LoadAccountsEvent>(_onLoadAccounts);
    on<AddAccountEvent>(_onAddAccount);
    on<UpdateAccountEvent>(_onUpdateAccount);
    on<DeleteAccountEvent>(_onDeleteAccount);
  }

  Future<void> _onLoadAccounts(
    LoadAccountsEvent event,
    Emitter<AccountState> emit,
  ) async {
    emit(AccountLoading());
    final result = await getAccounts();
    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (accounts) => emit(AccountLoaded(accounts: accounts)),
    );
  }

  Future<void> _onAddAccount(
    AddAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    final result = await createAccount(event.account);
    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (_) => add(const LoadAccountsEvent()),
    );
  }

  Future<void> _onUpdateAccount(
    UpdateAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    final result = await updateAccount(event.account);
    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (_) => add(const LoadAccountsEvent()),
    );
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    final result = await deleteAccount(event.id);
    result.fold(
      (failure) => emit(AccountError(failure.message)),
      (_) => add(const LoadAccountsEvent()),
    );
  }
}
