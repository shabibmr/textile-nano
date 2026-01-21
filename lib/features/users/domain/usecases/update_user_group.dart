import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_group.dart';
import '../repositories/user_group_repository.dart';

class UpdateUserGroup {
  final UserGroupRepository repository;

  UpdateUserGroup(this.repository);

  Future<Either<Failure, UserGroup>> call(UserGroup params) async {
    return await repository.updateUserGroup(params);
  }
}
