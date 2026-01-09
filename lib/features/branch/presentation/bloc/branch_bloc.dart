import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/branch_usecases.dart';
import 'branch_event.dart';
import 'branch_state.dart';

class BranchBloc extends Bloc<BranchEvent, BranchState> {
  final GetBranches getBranches;
  final GetBranch getBranch;
  final CreateBranch createBranch;
  final UpdateBranch updateBranch;
  final DeleteBranch deleteBranch;

  BranchBloc({
    required this.getBranches,
    required this.getBranch,
    required this.createBranch,
    required this.updateBranch,
    required this.deleteBranch,
  }) : super(BranchInitial()) {
    on<LoadBranchesEvent>(_onLoadBranches);
    on<LoadBranchEvent>(_onLoadBranch);
    on<CreateBranchEvent>(_onCreateBranch);
    on<UpdateBranchEvent>(_onUpdateBranch);
    on<DeleteBranchEvent>(_onDeleteBranch);
  }

  Future<void> _onLoadBranches(
    LoadBranchesEvent event,
    Emitter<BranchState> emit,
  ) async {
    emit(BranchLoading());
    final result = await getBranches();
    result.fold(
      (failure) => emit(BranchError(failure.message)),
      (branches) => emit(BranchesLoaded(branches)),
    );
  }

  Future<void> _onLoadBranch(
    LoadBranchEvent event,
    Emitter<BranchState> emit,
  ) async {
    emit(BranchLoading());
    final result = await getBranch(event.id);
    result.fold(
      (failure) => emit(BranchError(failure.message)),
      (branch) => emit(BranchLoaded(branch)),
    );
  }

  Future<void> _onCreateBranch(
    CreateBranchEvent event,
    Emitter<BranchState> emit,
  ) async {
    emit(BranchLoading());
    final result = await createBranch(event.branch);
    result.fold(
      (failure) => emit(BranchError(failure.message)),
      (branch) =>
          emit(const BranchOperationSuccess('Branch created successfully')),
    );
  }

  Future<void> _onUpdateBranch(
    UpdateBranchEvent event,
    Emitter<BranchState> emit,
  ) async {
    emit(BranchLoading());
    final result = await updateBranch(event.branch);
    result.fold(
      (failure) => emit(BranchError(failure.message)),
      (branch) =>
          emit(const BranchOperationSuccess('Branch updated successfully')),
    );
  }

  Future<void> _onDeleteBranch(
    DeleteBranchEvent event,
    Emitter<BranchState> emit,
  ) async {
    emit(BranchLoading());
    final result = await deleteBranch(event.id);
    result.fold(
      (failure) => emit(BranchError(failure.message)),
      (_) => emit(const BranchOperationSuccess('Branch deleted successfully')),
    );
  }
}
