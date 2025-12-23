import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/accounting/ledger.dart' as core;
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';
import '../mappers/account_mapper.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountRemoteDataSource remoteDataSource;

  AccountRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Account>>> getAccounts() async {
    try {
      final models = await remoteDataSource.getAccounts();
      return Right(models.map((m) => AccountMapper.fromLedger(m)).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Account>> getAccount(String id) async {
    try {
      final accounts = await remoteDataSource.getAccounts();
      final account = accounts.firstWhere((a) => a.ledgerId?.toString() == id);
      return Right(AccountMapper.fromLedger(account));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Account not found'));
    }
  }

  @override
  Future<Either<Failure, Account>> createAccount(Account account) async {
    try {
      final model = AccountMapper.toLedger(account);
      final resultModel = await remoteDataSource.createAccount(model);
      return Right(AccountMapper.fromLedger(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Account>> updateAccount(Account account) async {
    try {
      final model = AccountMapper.toLedger(account);
      final resultModel = await remoteDataSource.updateAccount(model);
      return Right(AccountMapper.fromLedger(resultModel));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String id) async {
    try {
      await remoteDataSource.deleteAccount(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }
}
