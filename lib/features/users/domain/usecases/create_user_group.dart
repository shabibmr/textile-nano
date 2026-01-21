import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_group.dart';
import '../repositories/user_group_repository.dart';

class CreateUserGroup {
  final UserGroupRepository repository;

  CreateUserGroup(this.repository);

  Future<Either<Failure, UserGroup>> call(UserGroup params) async {
    return await repository.createUserGroup(params);
  }
}
