import 'package:equatable/equatable.dart';
import '../../domain/entities/user_group.dart';

abstract class UserGroupEvent extends Equatable {
  const UserGroupEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserGroups extends UserGroupEvent {
  const LoadUserGroups();
}

class CreateUserGroupEvent extends UserGroupEvent {
  final UserGroup userGroup;

  const CreateUserGroupEvent(this.userGroup);

  @override
  List<Object?> get props => [userGroup];
}

class UpdateUserGroupEvent extends UserGroupEvent {
  final UserGroup userGroup;

  const UpdateUserGroupEvent(this.userGroup);

  @override
  List<Object?> get props => [userGroup];
}

class DeleteUserGroupEvent extends UserGroupEvent {
  final int id;

  const DeleteUserGroupEvent(this.id);

  @override
  List<Object?> get props => [id];
}
