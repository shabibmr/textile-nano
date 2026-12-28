import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/godown.dart';
import '../bloc/inventory_bloc.dart';

class GodownListView extends StatefulWidget {
  const GodownListView({super.key});

  @override
  State<GodownListView> createState() => _GodownListViewState();
}

class _GodownListViewState extends State<GodownListView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search godowns...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
          ),
        ),
        Expanded(
          child: BlocBuilder<InventoryBloc, InventoryState>(
            builder: (context, state) {
              if (state is InventoryLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is! InventoryLoaded) return const SizedBox.shrink();
              final godowns = state.godowns.where((godown) {
                final name = godown.godownName?.toLowerCase() ?? '';
                return _searchQuery.isEmpty || name.contains(_searchQuery);
              }).toList();
              if (godowns.isEmpty) {
                return const Center(child: Text('No godowns yet.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: godowns.length,
                itemBuilder: (context, index) {
                  final godown = godowns[index];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.warehouse_outlined),
                      ),
                      title: Text(godown.godownName ?? 'Unnamed'),
                      subtitle: godown.address == null
                          ? null
                          : Text(godown.address!),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _edit(context, godown),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(context, godown),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _edit(BuildContext context, Godown godown) {
    final key = GlobalKey<GodownEditorState>();
    PopupEditor.show(
      context: context,
      title: 'Edit Godown',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: GodownEditor(key: key, godown: godown),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Godown godown) {
    final id = godown.id;
    if (id == null) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Godown'),
        content: Text('Delete ${godown.godownName ?? 'this godown'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<InventoryBloc>().add(DeleteGodownEvent('$id'));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class GodownEditor extends StatefulWidget {
  final Godown? godown;

  const GodownEditor({super.key, this.godown});

  @override
  State<GodownEditor> createState() => GodownEditorState();
}

class GodownEditorState extends State<GodownEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.godown?.godownName);
    _locationController = TextEditingController(text: widget.godown?.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final location = _locationController.text.trim();
    final godown = Godown(
      id: widget.godown?.id,
      godownName: _nameController.text.trim(),
      address: location.isEmpty ? null : location,
    );
    final bloc = context.read<InventoryBloc>();
    if (widget.godown == null) {
      bloc.add(AddGodownEvent(godown));
    } else {
      bloc.add(UpdateGodownEvent(godown));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Godown name',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
