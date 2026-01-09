import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/company_usecases.dart';
import 'company_event.dart';
import 'company_state.dart';

class CompanyBloc extends Bloc<CompanyEvent, CompanyState> {
  final GetCompanies getCompanies;
  final GetCompany getCompany;
  final CreateCompany createCompany;
  final UpdateCompany updateCompany;
  final DeleteCompany deleteCompany;

  CompanyBloc({
    required this.getCompanies,
    required this.getCompany,
    required this.createCompany,
    required this.updateCompany,
    required this.deleteCompany,
  }) : super(CompanyInitial()) {
    on<LoadCompaniesEvent>(_onLoadCompanies);
    on<LoadCompanyEvent>(_onLoadCompany);
    on<CreateCompanyEvent>(_onCreateCompany);
    on<UpdateCompanyEvent>(_onUpdateCompany);
    on<DeleteCompanyEvent>(_onDeleteCompany);
  }

  Future<void> _onLoadCompanies(
    LoadCompaniesEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(CompanyLoading());
    final result = await getCompanies();
    result.fold(
      (failure) => emit(CompanyError(failure.message)),
      (companies) => emit(CompaniesLoaded(companies)),
    );
  }

  Future<void> _onLoadCompany(
    LoadCompanyEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(CompanyLoading());
    final result = await getCompany(event.id);
    result.fold(
      (failure) => emit(CompanyError(failure.message)),
      (company) => emit(CompanyLoaded(company)),
    );
  }

  Future<void> _onCreateCompany(
    CreateCompanyEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(CompanyLoading());
    final result = await createCompany(event.company);
    result.fold(
      (failure) => emit(CompanyError(failure.message)),
      (company) =>
          emit(const CompanyOperationSuccess('Company created successfully')),
    );
  }

  Future<void> _onUpdateCompany(
    UpdateCompanyEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(CompanyLoading());
    final result = await updateCompany(event.company);
    result.fold(
      (failure) => emit(CompanyError(failure.message)),
      (company) =>
          emit(const CompanyOperationSuccess('Company updated successfully')),
    );
  }

  Future<void> _onDeleteCompany(
    DeleteCompanyEvent event,
    Emitter<CompanyState> emit,
  ) async {
    emit(CompanyLoading());
    final result = await deleteCompany(event.id);
    result.fold(
      (failure) => emit(CompanyError(failure.message)),
      (_) =>
          emit(const CompanyOperationSuccess('Company deleted successfully')),
    );
  }
}
