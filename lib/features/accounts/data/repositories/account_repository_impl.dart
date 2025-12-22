import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/models/accounting/ledger.dart' as core;
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountRemoteDataSource remoteDataSource;

  AccountRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Account>>> getAccounts() async {
    try {
      final models = await remoteDataSource.getAccounts();
      return Right(models.map((m) => m.toEntity()).toList());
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
      final account = accounts.firstWhere((a) => a.id == id);
      return Right(account.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Account not found'));
    }
  }

  @override
  Future<Either<Failure, Account>> createAccount(Account account) async {
    try {
      // Note: Using Ledger from core models - may need entity conversion
      final model = core.Ledger(ledgerName: account.name); // TODO: Complete mapping
      final resultModel = await remoteDataSource.createAccount(model);
      return Right(resultModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, Account>> updateAccount(Account account) async {
    try {
      final model = AccountModel.fromEntity(account);
      final resultModel = await remoteDataSource.updateAccount(model);
      return Right(resultModel.toEntity());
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
