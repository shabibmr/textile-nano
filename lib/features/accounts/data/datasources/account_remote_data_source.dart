import 'package:dio/dio.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/models/accounting/ledger.dart';

class AccountRemoteDataSource {
  final Dio _dio;

  AccountRemoteDataSource(this._dio);

  Future<List<Ledger>> getAccounts() async {
    try {
      final response = await _dio.get(ApiConstants.accountsEndpoint);
      return (response.data as List)
          .map((json) => Ledger.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch accounts');
    }
  }

  Future<Ledger> createAccount(Ledger account) async {
    try {
      final response = await _dio.post(
        ApiConstants.accountsEndpoint,
        data: account.toJson(),
      );
      return Ledger.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create account');
    }
  }

  Future<Ledger> updateAccount(Ledger account) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.accountsEndpoint}/${account.ledgerId}',
        data: account.toJson(),
      );
      return Ledger.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update account');
    }
  }

  Future<void> deleteAccount(String id) async {
    try {
      await _dio.delete('${ApiConstants.accountsEndpoint}/$id');
    } catch (e) {
      throw ServerException('Failed to delete account');
    }
  }
}
