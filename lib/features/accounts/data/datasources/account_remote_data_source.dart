import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/account_model.dart';

@singleton
class AccountRemoteDataSource {
  final Dio _dio;

  AccountRemoteDataSource(this._dio);

  Future<List<AccountModel>> getAccounts() async {
    try {
      final response = await _dio.get(ApiConstants.accountsEndpoint);
      return (response.data as List)
          .map((json) => AccountModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch accounts');
    }
  }

  Future<AccountModel> createAccount(AccountModel account) async {
    try {
      final response = await _dio.post(
        ApiConstants.accountsEndpoint,
        data: account.toJson(),
      );
      return AccountModel.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create account');
    }
  }

  Future<AccountModel> updateAccount(AccountModel account) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.accountsEndpoint}/${account.id}',
        data: account.toJson(),
      );
      return AccountModel.fromJson(response.data);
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
