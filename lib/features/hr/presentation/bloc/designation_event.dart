import 'package:equatable/equatable.dart';
import '../../domain/entities/designation.dart';

abstract class DesignationEvent extends Equatable {
  const DesignationEvent();

  @override
  List<Object?> get props => [];
}

class LoadDesignations extends DesignationEvent {
  const LoadDesignations();
}

class CreateDesignationEvent extends DesignationEvent {
  final Designation designation;

  const CreateDesignationEvent(this.designation);

  @override
  List<Object?> get props => [designation];
}

class UpdateDesignationEvent extends DesignationEvent {
  final Designation designation;

  const UpdateDesignationEvent(this.designation);

  @override
  List<Object?> get props => [designation];
}

class DeleteDesignationEvent extends DesignationEvent {
  final int id;

  const DeleteDesignationEvent(this.id);

  @override
  List<Object?> get props => [id];
}
