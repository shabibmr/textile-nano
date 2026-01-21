import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_group.dart';

abstract class UserGroupRepository {
  Future<Either<Failure, List<UserGroup>>> getUserGroups();
  Future<Either<Failure, UserGroup>> createUserGroup(UserGroup userGroup);
  Future<Either<Failure, UserGroup>> updateUserGroup(UserGroup userGroup);
  Future<Either<Failure, void>> deleteUserGroup(int id);
}
