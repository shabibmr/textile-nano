import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/department.dart';
import '../repositories/department_repository.dart';

class CreateDepartment {
  final DepartmentRepository repository;

  CreateDepartment(this.repository);

  Future<Either<Failure, Department>> call(Department params) async {
    return await repository.createDepartment(params);
  }
}
