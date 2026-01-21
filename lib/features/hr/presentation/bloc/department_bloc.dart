import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_department.dart';
import '../../domain/usecases/delete_department.dart';
import '../../domain/usecases/get_departments.dart';
import '../../domain/usecases/update_department.dart';
import 'department_event.dart';
import 'department_state.dart';

class DepartmentBloc extends Bloc<DepartmentEvent, DepartmentState> {
  final GetDepartments getDepartments;
  final CreateDepartment createDepartment;
  final UpdateDepartment updateDepartment;
  final DeleteDepartment deleteDepartment;

  DepartmentBloc({
    required this.getDepartments,
    required this.createDepartment,
    required this.updateDepartment,
    required this.deleteDepartment,
  }) : super(DepartmentInitial()) {
    on<LoadDepartments>(_onLoadDepartments);
    on<CreateDepartmentEvent>(_onCreateDepartment);
    on<UpdateDepartmentEvent>(_onUpdateDepartment);
    on<DeleteDepartmentEvent>(_onDeleteDepartment);
  }

  Future<void> _onLoadDepartments(
    LoadDepartments event,
    Emitter<DepartmentState> emit,
  ) async {
    emit(DepartmentLoading());
    final result = await getDepartments();
    result.fold(
      (failure) => emit(DepartmentError(failure.message)),
      (departments) => emit(DepartmentLoaded(departments)),
    );
  }

  Future<void> _onCreateDepartment(
    CreateDepartmentEvent event,
    Emitter<DepartmentState> emit,
  ) async {
    final result = await createDepartment(event.department);
    result.fold((failure) => emit(DepartmentError(failure.message)), (_) {
      emit(const DepartmentOperationSuccess('Department created successfully'));
      add(const LoadDepartments());
    });
  }

  Future<void> _onUpdateDepartment(
    UpdateDepartmentEvent event,
    Emitter<DepartmentState> emit,
  ) async {
    final result = await updateDepartment(event.department);
    result.fold((failure) => emit(DepartmentError(failure.message)), (_) {
      emit(const DepartmentOperationSuccess('Department updated successfully'));
      add(const LoadDepartments());
    });
  }

  Future<void> _onDeleteDepartment(
    DeleteDepartmentEvent event,
    Emitter<DepartmentState> emit,
  ) async {
    final result = await deleteDepartment(event.id);
    result.fold((failure) => emit(DepartmentError(failure.message)), (_) {
      emit(const DepartmentOperationSuccess('Department deleted successfully'));
      add(const LoadDepartments());
    });
  }
}
