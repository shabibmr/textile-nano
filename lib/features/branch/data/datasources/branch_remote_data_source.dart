import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/branch.dart';

class BranchRemoteDataSource {
  final Dio _dio;

  BranchRemoteDataSource(this._dio);

  Future<List<Branch>> getBranches() async {
    try {
      final response = await _dio.get('/branches');
      return (response.data as List)
          .map((json) => Branch.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch branches');
    }
  }

  Future<Branch> getBranch(int id) async {
    try {
      final response = await _dio.get('/branches/$id');
      return Branch.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to fetch branch');
    }
  }

  Future<Branch> createBranch(Branch branch) async {
    try {
      final response = await _dio.post(
        '/branches',
        data: branch.toJson(),
      );
      return Branch.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to create branch');
    }
  }

  Future<Branch> updateBranch(Branch branch) async {
    try {
      final response = await _dio.put(
        '/branches/${branch.branchId}',
        data: branch.toJson(),
      );
      return Branch.fromJson(response.data);
    } catch (e) {
      throw ServerException('Failed to update branch');
    }
  }

  Future<void> deleteBranch(int id) async {
    try {
      await _dio.delete('/branches/$id');
    } catch (e) {
      throw ServerException('Failed to delete branch');
    }
  }
}
