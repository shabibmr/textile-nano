import 'package:equatable/equatable.dart';
import '../../domain/entities/user_group.dart';

abstract class UserGroupState extends Equatable {
  const UserGroupState();

  @override
  List<Object?> get props => [];
}

class UserGroupInitial extends UserGroupState {}

class UserGroupLoading extends UserGroupState {}

class UserGroupLoaded extends UserGroupState {
  final List<UserGroup> userGroups;

  const UserGroupLoaded(this.userGroups);

  @override
  List<Object?> get props => [userGroups];
}

class UserGroupOperationSuccess extends UserGroupState {
  final String message;

  const UserGroupOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class UserGroupError extends UserGroupState {
  final String message;

  const UserGroupError(this.message);

  @override
  List<Object?> get props => [message];
}
