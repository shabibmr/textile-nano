import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/user_group.dart';
import '../../domain/repositories/user_group_repository.dart';
import '../../domain/usecases/create_user_group.dart';
import '../../domain/usecases/delete_user_group.dart';
import '../../domain/usecases/get_user_groups.dart';
import '../../domain/usecases/update_user_group.dart';
import '../bloc/user_group_bloc.dart';
import '../bloc/user_group_event.dart';
import '../bloc/user_group_state.dart';
import '../widgets/user_group_editor_dialog.dart';

class UserGroupsPage extends StatelessWidget {
  const UserGroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = context.read<UserGroupRepository>();
        return UserGroupBloc(
          getUserGroups: GetUserGroups(repository),
          createUserGroup: CreateUserGroup(repository),
          updateUserGroup: UpdateUserGroup(repository),
          deleteUserGroup: DeleteUserGroup(repository),
        )..add(const LoadUserGroups());
      },
      child: const UserGroupsView(),
    );
  }
}

class UserGroupsView extends StatelessWidget {
  const UserGroupsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'User Groups',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => _showEditor(context),
                icon: const Icon(Icons.add),
                tooltip: 'Add User Group',
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocConsumer<UserGroupBloc, UserGroupState>(
            listener: (context, state) {
              if (state is UserGroupOperationSuccess) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              } else if (state is UserGroupError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is UserGroupLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is UserGroupLoaded) {
                if (state.userGroups.isEmpty) {
                  return const Center(child: Text('No user groups found'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.userGroups.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final group = state.userGroups[index];
                    return UserGroupCard(group: group);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _showEditor(BuildContext context, [UserGroup? group]) {
    final key = GlobalKey<UserGroupEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: group == null ? 'Add User Group' : 'Edit User Group',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<UserGroupBloc>(),
        child: UserGroupEditorDialog(key: key, userGroup: group),
      ),
    );
  }
}

class UserGroupCard extends StatelessWidget {
  final UserGroup group;

  const UserGroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: group.isActive
              ? Colors.green.shade100
              : Colors.grey.shade200,
          child: Icon(
            Icons.group,
            color: group.isActive ? Colors.green : Colors.grey,
          ),
        ),
        title: Text(group.name),
        subtitle: Text(group.description ?? 'No description'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditor(context, group),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context, group),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditor(BuildContext context, UserGroup group) {
    final key = GlobalKey<UserGroupEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: 'Edit User Group',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<UserGroupBloc>(),
        child: UserGroupEditorDialog(key: key, userGroup: group),
      ),
    );
  }

  void _confirmDelete(BuildContext context, UserGroup group) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete User Group'),
        content: Text('Are you sure you want to delete ${group.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<UserGroupBloc>().add(DeleteUserGroupEvent(group.id));
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
