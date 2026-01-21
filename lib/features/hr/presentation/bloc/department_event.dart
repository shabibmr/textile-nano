import 'package:equatable/equatable.dart';
import '../../domain/entities/department.dart';

abstract class DepartmentEvent extends Equatable {
  const DepartmentEvent();

  @override
  List<Object?> get props => [];
}

class LoadDepartments extends DepartmentEvent {
  const LoadDepartments();
}

class CreateDepartmentEvent extends DepartmentEvent {
  final Department department;

  const CreateDepartmentEvent(this.department);

  @override
  List<Object?> get props => [department];
}

class UpdateDepartmentEvent extends DepartmentEvent {
  final Department department;

  const UpdateDepartmentEvent(this.department);

  @override
  List<Object?> get props => [department];
}

class DeleteDepartmentEvent extends DepartmentEvent {
  final int id;

  const DeleteDepartmentEvent(this.id);

  @override
  List<Object?> get props => [id];
}
