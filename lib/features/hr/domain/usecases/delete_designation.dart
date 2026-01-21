import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/designation_repository.dart';

class DeleteDesignation {
  final DesignationRepository repository;

  DeleteDesignation(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteDesignation(id);
  }
}
