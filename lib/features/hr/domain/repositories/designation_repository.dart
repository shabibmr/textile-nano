import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/designation.dart';

abstract class DesignationRepository {
  Future<Either<Failure, List<Designation>>> getDesignations();
  Future<Either<Failure, Designation>> createDesignation(
    Designation designation,
  );
  Future<Either<Failure, Designation>> updateDesignation(
    Designation designation,
  );
  Future<Either<Failure, void>> deleteDesignation(int id);
}
