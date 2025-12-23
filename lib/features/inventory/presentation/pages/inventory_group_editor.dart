import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/inventory_group.dart';
import '../bloc/inventory_bloc.dart';

class InventoryGroupEditor extends StatefulWidget {
  final InventoryGroup? group;
  final List<InventoryGroup> allGroups;

  const InventoryGroupEditor({
    super.key,
    this.group,
    required this.allGroups,
  });

  @override
  State<InventoryGroupEditor> createState() => InventoryGroupEditorState();
}

class InventoryGroupEditorState extends State<InventoryGroupEditor> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  InventoryGroup? _selectedParent;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group?.name ?? '');
    // If editing, find the parent in the list (by checking ID equality)
    if (widget.group?.parent != null) {
      try {
        _selectedParent = widget.allGroups.firstWhere(
          (g) => g.id == widget.group!.parent!.id,
        );
      } catch (_) {
        // Parent might not be in the list or deleted
        _selectedParent = null; 
        // Or if we have the object but not in list, might want to keep it?
        // For now, if not in list, we reset.
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void save() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final newGroup = InventoryGroup(
        id: widget.group?.id,
        name: name,
        parent: _selectedParent,
      );

      if (widget.group == null) {
        context.read<InventoryBloc>().add(AddInventoryGroupEvent(newGroup));
      } else {
        context.read<InventoryBloc>().add(UpdateInventoryGroupEvent(newGroup));
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter out self from parent options to avoid cycles (simple check)
    final parentOptions = widget.allGroups.where((g) {
        if (widget.group == null) return true;
        return g.id != widget.group!.id;
    }).toList();

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Group Name',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<InventoryGroup>(
            value: _selectedParent,
            decoration: const InputDecoration(
              labelText: 'Parent Group (Optional)',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<InventoryGroup>(
                value: null,
                child: Text('None'),
              ),
              ...parentOptions.map((group) {
                return DropdownMenuItem<InventoryGroup>(
                  value: group,
                  child: Text(group.name ?? 'Unknown'),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedParent = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
