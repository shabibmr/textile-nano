import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/department.dart';
import '../bloc/department_bloc.dart';
import '../bloc/department_event.dart';

class DepartmentEditorDialog extends StatefulWidget {
  final Department? department;

  const DepartmentEditorDialog({super.key, this.department});

  @override
  State<DepartmentEditorDialog> createState() => DepartmentEditorDialogState();
}

class DepartmentEditorDialogState extends State<DepartmentEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.department?.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void save() {
    if (_formKey.currentState!.validate()) {
      final department = Department(
        id: widget.department?.id ?? 0,
        name: _nameController.text,
        headEmployeeId: widget.department?.headEmployeeId,
      );

      if (widget.department == null) {
        context.read<DepartmentBloc>().add(CreateDepartmentEvent(department));
      } else {
        context.read<DepartmentBloc>().add(UpdateDepartmentEvent(department));
      }
      Navigator.of(context).pop();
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
                labelText: 'Department Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            // TODO: Add Head Employee selection when Employee module is ready
          ],
        ),
      ),
    );
  }
}
