import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/user_group.dart';
import '../../domain/repositories/user_group_repository.dart';
import '../datasources/user_group_remote_data_source.dart';

class UserGroupRepositoryImpl implements UserGroupRepository {
  final UserGroupRemoteDataSource remoteDataSource;

  UserGroupRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<UserGroup>>> getUserGroups() async {
    try {
      final remoteData = await remoteDataSource.getUserGroups();
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserGroup>> createUserGroup(
    UserGroup userGroup,
  ) async {
    try {
      final remoteData = await remoteDataSource.createUserGroup(userGroup);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserGroup>> updateUserGroup(
    UserGroup userGroup,
  ) async {
    try {
      final remoteData = await remoteDataSource.updateUserGroup(userGroup);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserGroup(int id) async {
    try {
      await remoteDataSource.deleteUserGroup(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
