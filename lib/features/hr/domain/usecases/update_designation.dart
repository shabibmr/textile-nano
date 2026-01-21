import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/designation.dart';
import '../repositories/designation_repository.dart';

class UpdateDesignation {
  final DesignationRepository repository;

  UpdateDesignation(this.repository);

  Future<Either<Failure, Designation>> call(Designation params) async {
    return await repository.updateDesignation(params);
  }
}
