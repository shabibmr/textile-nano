import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/department.dart';
import '../repositories/department_repository.dart';

class GetDepartments {
  final DepartmentRepository repository;

  GetDepartments(this.repository);

  Future<Either<Failure, List<Department>>> call() async {
    return await repository.getDepartments();
  }
}
