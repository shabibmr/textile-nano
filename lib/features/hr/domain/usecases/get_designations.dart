import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/designation.dart';
import '../repositories/designation_repository.dart';

class GetDesignations {
  final DesignationRepository repository;

  GetDesignations(this.repository);

  Future<Either<Failure, List<Designation>>> call() async {
    return await repository.getDesignations();
  }
}
