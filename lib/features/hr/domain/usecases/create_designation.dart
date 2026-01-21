import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/designation.dart';
import '../repositories/designation_repository.dart';

class CreateDesignation {
  final DesignationRepository repository;

  CreateDesignation(this.repository);

  Future<Either<Failure, Designation>> call(Designation params) async {
    return await repository.createDesignation(params);
  }
}
