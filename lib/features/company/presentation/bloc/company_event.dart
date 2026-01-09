import 'package:equatable/equatable.dart';
import '../../domain/entities/company.dart';

abstract class CompanyEvent extends Equatable {
  const CompanyEvent();

  @override
  List<Object?> get props => [];
}

class LoadCompaniesEvent extends CompanyEvent {}

class LoadCompanyEvent extends CompanyEvent {
  final int id;

  const LoadCompanyEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateCompanyEvent extends CompanyEvent {
  final Company company;

  const CreateCompanyEvent(this.company);

  @override
  List<Object?> get props => [company];
}

class UpdateCompanyEvent extends CompanyEvent {
  final Company company;

  const UpdateCompanyEvent(this.company);

  @override
  List<Object?> get props => [company];
}

class DeleteCompanyEvent extends CompanyEvent {
  final int id;

  const DeleteCompanyEvent(this.id);

  @override
  List<Object?> get props => [id];
}
