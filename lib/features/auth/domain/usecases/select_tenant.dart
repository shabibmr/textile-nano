import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class SelectTenant {
  final AuthRepository repository;

  SelectTenant(this.repository);

  Future<Either<Failure, void>> call(String tenantId) async {
    return await repository.selectTenant(tenantId);
  }
}
