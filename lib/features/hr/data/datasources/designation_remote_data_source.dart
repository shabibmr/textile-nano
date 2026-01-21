import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/designation_model.dart';
import '../../domain/entities/designation.dart';

abstract class DesignationRemoteDataSource {
  Future<List<DesignationModel>> getDesignations();
  Future<DesignationModel> createDesignation(Designation designation);
  Future<DesignationModel> updateDesignation(Designation designation);
  Future<void> deleteDesignation(int id);
}

class DesignationRemoteDataSourceImpl implements DesignationRemoteDataSource {
  final Dio client;

  DesignationRemoteDataSourceImpl({required this.client});

  @override
  Future<List<DesignationModel>> getDesignations() async {
    try {
      final response = await client.get('/designations');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data
            .map((json) => DesignationModel.fromBackendJson(json))
            .toList();
      } else {
        throw ServerException('Failed to load designations');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<DesignationModel> createDesignation(Designation designation) async {
    try {
      final model = designation is DesignationModel
          ? designation
          : DesignationModel(
              id: designation.id,
              name: designation.name,
              parentDesignationId: designation.parentDesignationId,
              description: designation.description,
            );

      final response = await client.post(
        '/designations',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return DesignationModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to create designation');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<DesignationModel> updateDesignation(Designation designation) async {
    try {
      final model = designation is DesignationModel
          ? designation
          : DesignationModel(
              id: designation.id,
              name: designation.name,
              parentDesignationId: designation.parentDesignationId,
              description: designation.description,
            );

      final response = await client.put(
        '/designations/${designation.id}',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 200) {
        return DesignationModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to update designation');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteDesignation(int id) async {
    try {
      final response = await client.delete('/designations/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete designation');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
