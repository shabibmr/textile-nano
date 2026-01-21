import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/department.dart';
import '../../domain/repositories/department_repository.dart';
import '../../domain/usecases/create_department.dart';
import '../../domain/usecases/delete_department.dart';
import '../../domain/usecases/get_departments.dart';
import '../../domain/usecases/update_department.dart';
import '../bloc/department_bloc.dart';
import '../bloc/department_event.dart';
import '../bloc/department_state.dart';
import '../widgets/department_editor_dialog.dart';

class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = context.read<DepartmentRepository>();
        return DepartmentBloc(
          getDepartments: GetDepartments(repository),
          createDepartment: CreateDepartment(repository),
          updateDepartment: UpdateDepartment(repository),
          deleteDepartment: DeleteDepartment(repository),
        )..add(const LoadDepartments());
      },
      child: const DepartmentsView(),
    );
  }
}

class DepartmentsView extends StatelessWidget {
  const DepartmentsView({super.key});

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
                'Departments',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => _showEditor(context),
                icon: const Icon(Icons.add),
                tooltip: 'Add Department',
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocConsumer<DepartmentBloc, DepartmentState>(
            listener: (context, state) {
              if (state is DepartmentOperationSuccess) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              } else if (state is DepartmentError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is DepartmentLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DepartmentLoaded) {
                if (state.departments.isEmpty) {
                  return const Center(child: Text('No departments found'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.departments.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final department = state.departments[index];
                    return DepartmentCard(department: department);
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

  void _showEditor(BuildContext context, [Department? department]) {
    final key = GlobalKey<DepartmentEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: department == null ? 'Add Department' : 'Edit Department',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<DepartmentBloc>(),
        child: DepartmentEditorDialog(key: key, department: department),
      ),
    );
  }
}

class DepartmentCard extends StatelessWidget {
  final Department department;

  const DepartmentCard({super.key, required this.department});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.business, color: Colors.blue),
        ),
        title: Text(department.name),
        // subtitle: Text('Head: ${department.headEmployeeId ?? 'None'}'), // Placeholder
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditor(context, department),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context, department),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditor(BuildContext context, Department department) {
    final key = GlobalKey<DepartmentEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: 'Edit Department',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<DepartmentBloc>(),
        child: DepartmentEditorDialog(key: key, department: department),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Department department) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Department'),
        content: Text('Are you sure you want to delete ${department.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<DepartmentBloc>().add(
                DeleteDepartmentEvent(department.id),
              );
              Navigator.pop(diagContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
