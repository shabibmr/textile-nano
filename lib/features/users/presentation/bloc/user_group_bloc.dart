import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_user_group.dart';
import '../../domain/usecases/delete_user_group.dart';
import '../../domain/usecases/get_user_groups.dart';
import '../../domain/usecases/update_user_group.dart';
import 'user_group_event.dart';
import 'user_group_state.dart';

class UserGroupBloc extends Bloc<UserGroupEvent, UserGroupState> {
  final GetUserGroups getUserGroups;
  final CreateUserGroup createUserGroup;
  final UpdateUserGroup updateUserGroup;
  final DeleteUserGroup deleteUserGroup;

  UserGroupBloc({
    required this.getUserGroups,
    required this.createUserGroup,
    required this.updateUserGroup,
    required this.deleteUserGroup,
  }) : super(UserGroupInitial()) {
    on<LoadUserGroups>(_onLoadUserGroups);
    on<CreateUserGroupEvent>(_onCreateUserGroup);
    on<UpdateUserGroupEvent>(_onUpdateUserGroup);
    on<DeleteUserGroupEvent>(_onDeleteUserGroup);
  }

  Future<void> _onLoadUserGroups(
    LoadUserGroups event,
    Emitter<UserGroupState> emit,
  ) async {
    emit(UserGroupLoading());
    final result = await getUserGroups();
    result.fold(
      (failure) => emit(UserGroupError(failure.message)),
      (userGroups) => emit(UserGroupLoaded(userGroups)),
    );
  }

  Future<void> _onCreateUserGroup(
    CreateUserGroupEvent event,
    Emitter<UserGroupState> emit,
  ) async {
    // emit(UserGroupLoading());
    final result = await createUserGroup(event.userGroup);
    result.fold((failure) => emit(UserGroupError(failure.message)), (_) {
      emit(const UserGroupOperationSuccess('User Group created successfully'));
      add(const LoadUserGroups());
    });
  }

  Future<void> _onUpdateUserGroup(
    UpdateUserGroupEvent event,
    Emitter<UserGroupState> emit,
  ) async {
    final result = await updateUserGroup(event.userGroup);
    result.fold((failure) => emit(UserGroupError(failure.message)), (_) {
      emit(const UserGroupOperationSuccess('User Group updated successfully'));
      add(const LoadUserGroups());
    });
  }

  Future<void> _onDeleteUserGroup(
    DeleteUserGroupEvent event,
    Emitter<UserGroupState> emit,
  ) async {
    final result = await deleteUserGroup(event.id);
    result.fold((failure) => emit(UserGroupError(failure.message)), (_) {
      emit(const UserGroupOperationSuccess('User Group deleted successfully'));
      add(const LoadUserGroups());
    });
  }
}
