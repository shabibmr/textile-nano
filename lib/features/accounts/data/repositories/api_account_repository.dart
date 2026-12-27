import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

class ApiAccountRepository implements AccountRepository {
  final Dio _dio;

  ApiAccountRepository(this._dio);

  @override
  Future<Either<Failure, List<Account>>> getAccounts() async {
    try {
      final response = await _dio.get('/ledgers');
      final rows = response.data as List;
      return Right(rows.map((row) => _account(Map<String, dynamic>.from(row))).toList());
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Account>> getAccount(String id) async {
    try {
      final response = await _dio.get('/ledgers/$id');
      return Right(_account(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Account>> createAccount(Account account) async {
    try {
      final response = await _dio.post('/ledgers', data: _body(account));
      return Right(_account(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, Account>> updateAccount(Account account) async {
    try {
      final response = await _dio.put('/ledgers/${account.id}', data: _body(account));
      return Right(_account(Map<String, dynamic>.from(response.data)));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String id) async {
    try {
      await _dio.delete('/ledgers/$id');
      return const Right(null);
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Map<String, dynamic> _body(Account account) {
    return {
      'ledger_name': account.name,
      'opening_balance_value': account.currentBalance,
      'is_active': account.isActive,
    };
  }

  Account _account(Map<String, dynamic> json) {
    final ledgerType = '${json['ledger_type'] ?? ''}'.toLowerCase();
    // The account group decides the tab. Ledgers without a group fall back to
    // their ledger type.
    final group = json['group'];
    final type = switch (group is Map ? group['nature'] : null) {
      'Assets' => AccountType.asset,
      'Liabilities' => AccountType.liability,
      'Equities' => AccountType.equity,
      'Income' => AccountType.income,
      'Expense' => AccountType.expense,
      _ => ledgerType == 'vendor'
          ? AccountType.liability
          : ledgerType == 'customer'
              ? AccountType.asset
              : AccountType.expense,
    };
    final id = json['ledger_id'] ?? json['ledgerId'];
    return Account(
      id: '$id',
      name: '${json['ledger_name'] ?? json['ledgerName'] ?? ''}',
      code: '$id',
      type: type,
      currentBalance: double.tryParse('${json['opening_balance_value'] ?? 0}') ?? 0,
      isActive: json['is_active'] != false,
    );
  }
}
