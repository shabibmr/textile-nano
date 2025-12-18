import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

@injectable
class SelectTenant {
  final AuthRepository repository;

  SelectTenant(this.repository);

  Future<Either<Failure, String>> call(String tenantId) async {
    return await repository.selectTenant(tenantId);
  }
}
