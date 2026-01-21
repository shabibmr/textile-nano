import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/designation.dart';
import '../bloc/designation_bloc.dart';
import '../bloc/designation_event.dart';

class DesignationEditorDialog extends StatefulWidget {
  final Designation? designation;
  final List<Designation> availableParents;

  const DesignationEditorDialog({
    super.key,
    this.designation,
    this.availableParents = const [],
  });

  @override
  State<DesignationEditorDialog> createState() =>
      DesignationEditorDialogState();
}

class DesignationEditorDialogState extends State<DesignationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  int? _selectedParentId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.designation?.name);
    _descriptionController = TextEditingController(
      text: widget.designation?.description,
    );
    _selectedParentId = widget.designation?.parentDesignationId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void save() {
    if (_formKey.currentState!.validate()) {
      final designation = Designation(
        id: widget.designation?.id ?? 0,
        name: _nameController.text,
        parentDesignationId: _selectedParentId,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
      );

      if (widget.designation == null) {
        context.read<DesignationBloc>().add(
          CreateDesignationEvent(designation),
        );
      } else {
        context.read<DesignationBloc>().add(
          UpdateDesignationEvent(designation),
        );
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
                labelText: 'Designation Name',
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
            DropdownButtonFormField<int>(
              initialValue: _selectedParentId,
              decoration: const InputDecoration(
                labelText: 'Parent Designation',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int>(value: null, child: Text('None')),
                ...widget.availableParents
                    .where(
                      (d) => d.id != widget.designation?.id,
                    ) // Avoid self-parenting
                    .map((d) {
                      return DropdownMenuItem<int>(
                        value: d.id,
                        child: Text(d.name),
                      );
                    }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedParentId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
