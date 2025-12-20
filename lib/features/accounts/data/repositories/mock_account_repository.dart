import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

class MockAccountRepository implements AccountRepository {
  final List<Account> _accounts = [
    const Account(
      id: '1',
      name: 'Cash in Hand',
      code: 'CASH',
      type: AccountType.asset,
      currentBalance: 5000.0,
    ),
    Account(
      id: '2',
      name: 'Bank Account',
      code: 'BANK',
      type: AccountType.asset,
      currentBalance: 15000.0,
    ),
  ];

  @override
  Future<Either<Failure, List<Account>>> getAccounts() async {
    await Future.delayed(const Duration(seconds: 1));
    return Right(_accounts);
  }

  @override
  Future<Either<Failure, Account>> getAccount(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final account = _accounts.firstWhere((a) => a.id == id);
      return Right(account);
    } catch (e) {
      return Left(ServerFailure('Account not found'));
    }
  }

  @override
  Future<Either<Failure, Account>> createAccount(Account account) async {
    await Future.delayed(const Duration(seconds: 1));
    // Manually create new account with ID
    // Final check on Account structure might be needed, assuming it's simple
    final newAccount = Account(
      id: const Uuid().v4(),
      name: account.name,
      code: account.code,
      type: account.type,
      currentBalance: account.currentBalance,
      description: account.description,
    );
    _accounts.add(newAccount);
    return Right(newAccount);
  }

  @override
  Future<Either<Failure, Account>> updateAccount(Account account) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _accounts.indexWhere((a) => a.id == account.id);
    if (index != -1) {
      _accounts[index] = account;
      return Right(account);
    }
    return Left(ServerFailure('Account not found'));
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    _accounts.removeWhere((a) => a.id == id);
    return const Right(null);
  }
}
