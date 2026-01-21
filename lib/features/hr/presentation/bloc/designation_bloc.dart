import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_designation.dart';
import '../../domain/usecases/delete_designation.dart';
import '../../domain/usecases/get_designations.dart';
import '../../domain/usecases/update_designation.dart';
import 'designation_event.dart';
import 'designation_state.dart';

class DesignationBloc extends Bloc<DesignationEvent, DesignationState> {
  final GetDesignations getDesignations;
  final CreateDesignation createDesignation;
  final UpdateDesignation updateDesignation;
  final DeleteDesignation deleteDesignation;

  DesignationBloc({
    required this.getDesignations,
    required this.createDesignation,
    required this.updateDesignation,
    required this.deleteDesignation,
  }) : super(DesignationInitial()) {
    on<LoadDesignations>(_onLoadDesignations);
    on<CreateDesignationEvent>(_onCreateDesignation);
    on<UpdateDesignationEvent>(_onUpdateDesignation);
    on<DeleteDesignationEvent>(_onDeleteDesignation);
  }

  Future<void> _onLoadDesignations(
    LoadDesignations event,
    Emitter<DesignationState> emit,
  ) async {
    emit(DesignationLoading());
    final result = await getDesignations();
    result.fold(
      (failure) => emit(DesignationError(failure.message)),
      (designations) => emit(DesignationLoaded(designations)),
    );
  }

  Future<void> _onCreateDesignation(
    CreateDesignationEvent event,
    Emitter<DesignationState> emit,
  ) async {
    final result = await createDesignation(event.designation);
    result.fold((failure) => emit(DesignationError(failure.message)), (_) {
      emit(
        const DesignationOperationSuccess('Designation created successfully'),
      );
      add(const LoadDesignations());
    });
  }

  Future<void> _onUpdateDesignation(
    UpdateDesignationEvent event,
    Emitter<DesignationState> emit,
  ) async {
    final result = await updateDesignation(event.designation);
    result.fold((failure) => emit(DesignationError(failure.message)), (_) {
      emit(
        const DesignationOperationSuccess('Designation updated successfully'),
      );
      add(const LoadDesignations());
    });
  }

  Future<void> _onDeleteDesignation(
    DeleteDesignationEvent event,
    Emitter<DesignationState> emit,
  ) async {
    final result = await deleteDesignation(event.id);
    result.fold((failure) => emit(DesignationError(failure.message)), (_) {
      emit(
        const DesignationOperationSuccess('Designation deleted successfully'),
      );
      add(const LoadDesignations());
    });
  }
}
