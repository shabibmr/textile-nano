import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_group_model.dart';
import '../../domain/entities/user_group.dart';

abstract class UserGroupRemoteDataSource {
  Future<List<UserGroupModel>> getUserGroups();
  Future<UserGroupModel> createUserGroup(UserGroup userGroup);
  Future<UserGroupModel> updateUserGroup(UserGroup userGroup);
  Future<void> deleteUserGroup(int id);
}

class UserGroupRemoteDataSourceImpl implements UserGroupRemoteDataSource {
  final Dio client;

  UserGroupRemoteDataSourceImpl({required this.client});

  @override
  Future<List<UserGroupModel>> getUserGroups() async {
    try {
      final response = await client.get('/user-groups');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data
            .map((json) => UserGroupModel.fromBackendJson(json))
            .toList();
      } else {
        throw ServerException('Failed to load user groups');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserGroupModel> createUserGroup(UserGroup userGroup) async {
    try {
      // Cast to model to access toBackendJson
      final model = userGroup is UserGroupModel
          ? userGroup
          : UserGroupModel(
              id: userGroup.id,
              name: userGroup.name,
              description: userGroup.description,
              isActive: userGroup.isActive,
            );

      final response = await client.post(
        '/user-groups',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return UserGroupModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to create user group');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserGroupModel> updateUserGroup(UserGroup userGroup) async {
    try {
      final model = userGroup is UserGroupModel
          ? userGroup
          : UserGroupModel(
              id: userGroup.id,
              name: userGroup.name,
              description: userGroup.description,
              isActive: userGroup.isActive,
            );

      final response = await client.put(
        '/user-groups/${userGroup.id}',
        data: model.toBackendJson(),
      );

      if (response.statusCode == 200) {
        return UserGroupModel.fromBackendJson(response.data);
      } else {
        throw ServerException('Failed to update user group');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteUserGroup(int id) async {
    try {
      final response = await client.delete('/user-groups/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException('Failed to delete user group');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
