import 'package:equatable/equatable.dart';
import '../../domain/entities/branch.dart';

abstract class BranchEvent extends Equatable {
  const BranchEvent();

  @override
  List<Object?> get props => [];
}

class LoadBranchesEvent extends BranchEvent {}

class LoadBranchEvent extends BranchEvent {
  final int id;

  const LoadBranchEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateBranchEvent extends BranchEvent {
  final Branch branch;

  const CreateBranchEvent(this.branch);

  @override
  List<Object?> get props => [branch];
}

class UpdateBranchEvent extends BranchEvent {
  final Branch branch;

  const UpdateBranchEvent(this.branch);

  @override
  List<Object?> get props => [branch];
}

class DeleteBranchEvent extends BranchEvent {
  final int id;

  const DeleteBranchEvent(this.id);

  @override
  List<Object?> get props => [id];
}
