import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_group.dart';
import '../repositories/user_group_repository.dart';

class GetUserGroups {
  final UserGroupRepository repository;

  GetUserGroups(this.repository);

  Future<Either<Failure, List<UserGroup>>> call() async {
    return await repository.getUserGroups();
  }
}
