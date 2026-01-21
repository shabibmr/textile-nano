import 'package:equatable/equatable.dart';
import '../../domain/entities/designation.dart';

abstract class DesignationState extends Equatable {
  const DesignationState();

  @override
  List<Object?> get props => [];
}

class DesignationInitial extends DesignationState {}

class DesignationLoading extends DesignationState {}

class DesignationLoaded extends DesignationState {
  final List<Designation> designations;

  const DesignationLoaded(this.designations);

  @override
  List<Object?> get props => [designations];
}

class DesignationOperationSuccess extends DesignationState {
  final String message;

  const DesignationOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class DesignationError extends DesignationState {
  final String message;

  const DesignationError(this.message);

  @override
  List<Object?> get props => [message];
}
