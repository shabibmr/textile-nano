import 'package:equatable/equatable.dart';
import '../../domain/entities/company.dart';

abstract class CompanyState extends Equatable {
  const CompanyState();

  @override
  List<Object?> get props => [];
}

class CompanyInitial extends CompanyState {}

class CompanyLoading extends CompanyState {}

class CompaniesLoaded extends CompanyState {
  final List<Company> companies;

  const CompaniesLoaded(this.companies);

  @override
  List<Object?> get props => [companies];
}

class CompanyLoaded extends CompanyState {
  final Company company;

  const CompanyLoaded(this.company);

  @override
  List<Object?> get props => [company];
}

class CompanyOperationSuccess extends CompanyState {
  final String message;

  const CompanyOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class CompanyError extends CompanyState {
  final String message;

  const CompanyError(this.message);

  @override
  List<Object?> get props => [message];
}
