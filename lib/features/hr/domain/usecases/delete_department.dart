import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/department_repository.dart';

class DeleteDepartment {
  final DepartmentRepository repository;

  DeleteDepartment(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteDepartment(id);
  }
}
