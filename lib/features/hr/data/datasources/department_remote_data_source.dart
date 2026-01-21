import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/department_model.dart';
import '../../domain/entities/department.dart';

abstract class DepartmentRemoteDataSource {
  Future<List<DepartmentModel>> getDepartments();
  Future<DepartmentModel> createDepartment(Department department);
  Future<DepartmentModel> updateDepartment(Department department);
  Future<void> deleteDepartment(int id);
}

class DepartmentRemoteDataSourceImpl implements DepartmentRemoteDataSource {
  final Dio client;

  DepartmentRemoteDataSourceImpl({required this.client});

  @override
  Future<List<DepartmentModel>> getDepartments() async {
    try {
      final response = await client.get('/departments');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data
            .map((json) => DepartmentModel.fromBackendJson(json))
            .toList();
      } else {
        throw ServerException('Failed to load departments');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<DepartmentModel> createDepartment(Department department) async {
    try {
      final model = department is DepartmentModel
          ? department
          : DepartmentModel(
              id: department.id,
              name: department.name,
              headEmployeeId: department.headEmployeeId,
            );

      final response = await client.post(
        '/departments',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return DepartmentModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to create department');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<DepartmentModel> updateDepartment(Department department) async {
    try {
      final model = department is DepartmentModel
          ? department
          : DepartmentModel(
              id: department.id,
              name: department.name,
              headEmployeeId: department.headEmployeeId,
            );

      final response = await client.put(
        '/departments/${department.id}',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 200) {
        return DepartmentModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to update department');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteDepartment(int id) async {
    try {
      final response = await client.delete('/departments/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete department');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
