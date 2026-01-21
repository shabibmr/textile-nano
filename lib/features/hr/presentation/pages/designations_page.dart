import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/designation.dart';
import '../../domain/repositories/designation_repository.dart';
import '../../domain/usecases/create_designation.dart';
import '../../domain/usecases/delete_designation.dart';
import '../../domain/usecases/get_designations.dart';
import '../../domain/usecases/update_designation.dart';
import '../bloc/designation_bloc.dart';
import '../bloc/designation_event.dart';
import '../bloc/designation_state.dart';
import '../widgets/designation_editor_dialog.dart';

class DesignationsPage extends StatelessWidget {
  const DesignationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = context.read<DesignationRepository>();
        return DesignationBloc(
          getDesignations: GetDesignations(repository),
          createDesignation: CreateDesignation(repository),
          updateDesignation: UpdateDesignation(repository),
          deleteDesignation: DeleteDesignation(repository),
        )..add(const LoadDesignations());
      },
      child: const DesignationsView(),
    );
  }
}

class DesignationsView extends StatelessWidget {
  const DesignationsView({super.key});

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
                'Designations',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () => _showEditor(context),
                icon: const Icon(Icons.add),
                tooltip: 'Add Designation',
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocConsumer<DesignationBloc, DesignationState>(
            listener: (context, state) {
              if (state is DesignationOperationSuccess) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              } else if (state is DesignationError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is DesignationLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DesignationLoaded) {
                if (state.designations.isEmpty) {
                  return const Center(child: Text('No designations found'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.designations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final designation = state.designations[index];
                    return DesignationCard(
                      designation: designation,
                      allDesignations: state.designations,
                    );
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

  void _showEditor(
    BuildContext context, [
    Designation? designation,
    List<Designation> allDesignations = const [],
  ]) {
    // If adding, get current list from Bloc if possible, or pass it
    List<Designation> parents = allDesignations;
    if (parents.isEmpty) {
      // If invoked from FAB (add), we need to access the state to get parents
      final state = context.read<DesignationBloc>().state;
      if (state is DesignationLoaded) {
        parents = state.designations;
      }
    }

    final key = GlobalKey<DesignationEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: designation == null ? 'Add Designation' : 'Edit Designation',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<DesignationBloc>(),
        child: DesignationEditorDialog(
          key: key,
          designation: designation,
          availableParents: parents,
        ),
      ),
    );
  }
}

class DesignationCard extends StatelessWidget {
  final Designation designation;
  final List<Designation> allDesignations;

  const DesignationCard({
    super.key,
    required this.designation,
    required this.allDesignations,
  });

  @override
  Widget build(BuildContext context) {
    final parent = allDesignations
        .where((d) => d.id == designation.parentDesignationId)
        .firstOrNull;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple.shade100,
          child: Icon(Icons.badge, color: Colors.purple),
        ),
        title: Text(designation.name),
        subtitle: parent != null ? Text('Reports to: ${parent.name}') : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditor(context, designation),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context, designation),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditor(BuildContext context, Designation designation) {
    final key = GlobalKey<DesignationEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: 'Edit Designation',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<DesignationBloc>(),
        child: DesignationEditorDialog(
          key: key,
          designation: designation,
          availableParents: allDesignations,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Designation designation) {
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete Designation'),
        content: Text('Are you sure you want to delete ${designation.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<DesignationBloc>().add(
                DeleteDesignationEvent(designation.id),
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
