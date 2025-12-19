import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/account.dart';
import '../repositories/account_repository.dart';

@lazySingleton
class GetAccounts {
  final AccountRepository repository;

  GetAccounts(this.repository);

  Future<Either<Failure, List<Account>>> call() async {
    return await repository.getAccounts();
  }
}

@lazySingleton
class GetAccount {
  final AccountRepository repository;

  GetAccount(this.repository);

  Future<Either<Failure, Account>> call(String id) async {
    return await repository.getAccount(id);
  }
}

@lazySingleton
class CreateAccount {
  final AccountRepository repository;

  CreateAccount(this.repository);

  Future<Either<Failure, Account>> call(Account account) async {
    return await repository.createAccount(account);
  }
}

@lazySingleton
class UpdateAccount {
  final AccountRepository repository;

  UpdateAccount(this.repository);

  Future<Either<Failure, Account>> call(Account account) async {
    return await repository.updateAccount(account);
  }
}

@lazySingleton
class DeleteAccount {
  final AccountRepository repository;

  DeleteAccount(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteAccount(id);
  }
}
