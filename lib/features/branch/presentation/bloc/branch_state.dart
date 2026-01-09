import 'package:equatable/equatable.dart';
import '../../domain/entities/branch.dart';

abstract class BranchState extends Equatable {
  const BranchState();

  @override
  List<Object?> get props => [];
}

class BranchInitial extends BranchState {}

class BranchLoading extends BranchState {}

class BranchesLoaded extends BranchState {
  final List<Branch> branches;

  const BranchesLoaded(this.branches);

  @override
  List<Object?> get props => [branches];
}

class BranchLoaded extends BranchState {
  final Branch branch;

  const BranchLoaded(this.branch);

  @override
  List<Object?> get props => [branch];
}

class BranchOperationSuccess extends BranchState {
  final String message;

  const BranchOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class BranchError extends BranchState {
  final String message;

  const BranchError(this.message);

  @override
  List<Object?> get props => [message];
}
