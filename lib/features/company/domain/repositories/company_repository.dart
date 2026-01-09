import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/company.dart';

abstract class CompanyRepository {
  Future<Either<Failure, List<Company>>> getCompanies();
  Future<Either<Failure, Company>> getCompany(int id);
  Future<Either<Failure, Company>> createCompany(Company company);
  Future<Either<Failure, Company>> updateCompany(Company company);
  Future<Either<Failure, void>> deleteCompany(int id);
}
