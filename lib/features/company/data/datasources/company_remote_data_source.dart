import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/company.dart';

class CompanyRemoteDataSource {
  final Dio _dio;

  CompanyRemoteDataSource(this._dio);

  Future<List<Company>> getCompanies() async {
    try {
      final response = await _dio.get('/companies');
      return (response.data as List)
          .map((json) => Company.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch companies');
    }
  }

  Future<Company> getCompany(int id) async {
    try {
      final response = await _dio.get('/companies/$id');
      return Company.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to fetch company');
    }
  }

  Future<Company> createCompany(Company company) async {
    try {
      final response = await _dio.post(
        '/companies',
        data: company.toJson(),
      );
      return Company.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create company');
    }
  }

  Future<Company> updateCompany(Company company) async {
    try {
      final response = await _dio.put(
        '/companies/${company.companyId}',
        data: company.toJson(),
      );
      return Company.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update company');
    }
  }

  Future<void> deleteCompany(int id) async {
    try {
      await _dio.delete('/companies/$id');
    } catch (e) {
      throw ServerException('Failed to delete company');
    }
  }
}
