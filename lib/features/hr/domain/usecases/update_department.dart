import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/department.dart';
import '../repositories/department_repository.dart';

class UpdateDepartment {
  final DepartmentRepository repository;

  UpdateDepartment(this.repository);

  Future<Either<Failure, Department>> call(Department params) async {
    return await repository.updateDepartment(params);
  }
}
