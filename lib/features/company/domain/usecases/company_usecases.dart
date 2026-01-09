import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/company.dart';
import '../repositories/company_repository.dart';

class GetCompanies {
  final CompanyRepository repository;

  GetCompanies(this.repository);

  Future<Either<Failure, List<Company>>> call() async {
    return await repository.getCompanies();
  }
}

class GetCompany {
  final CompanyRepository repository;

  GetCompany(this.repository);

  Future<Either<Failure, Company>> call(int id) async {
    return await repository.getCompany(id);
  }
}

class CreateCompany {
  final CompanyRepository repository;

  CreateCompany(this.repository);

  Future<Either<Failure, Company>> call(Company company) async {
    return await repository.createCompany(company);
  }
}

class UpdateCompany {
  final CompanyRepository repository;

  UpdateCompany(this.repository);

  Future<Either<Failure, Company>> call(Company company) async {
    return await repository.updateCompany(company);
  }
}

class DeleteCompany {
  final CompanyRepository repository;

  DeleteCompany(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteCompany(id);
  }
}
