import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/user_group_repository.dart';

class DeleteUserGroup {
  final UserGroupRepository repository;

  DeleteUserGroup(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteUserGroup(id);
  }
}
