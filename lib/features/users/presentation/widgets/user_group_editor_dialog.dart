import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_group.dart';
import '../bloc/user_group_bloc.dart';
import '../bloc/user_group_event.dart';

class UserGroupEditorDialog extends StatefulWidget {
  final UserGroup? userGroup;

  const UserGroupEditorDialog({super.key, this.userGroup});

  @override
  State<UserGroupEditorDialog> createState() => UserGroupEditorDialogState();
}

class UserGroupEditorDialogState extends State<UserGroupEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userGroup?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.userGroup?.description ?? '',
    );
    _isActive = widget.userGroup?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void save() {
    if (_formKey.currentState!.validate()) {
      final userGroup = UserGroup(
        id: widget.userGroup?.id ?? 0,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        isActive: _isActive,
      );

      final bloc = context.read<UserGroupBloc>();
      if (widget.userGroup == null) {
        bloc.add(CreateUserGroupEvent(userGroup));
      } else {
        bloc.add(UpdateUserGroupEvent(userGroup));
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a group name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Active'),
              value: _isActive,
              onChanged: (val) => setState(() => _isActive = val),
              secondary: const Icon(Icons.check_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
