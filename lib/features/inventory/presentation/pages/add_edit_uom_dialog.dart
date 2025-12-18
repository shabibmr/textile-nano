import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';

class AddEditUomDialog extends StatefulWidget {
  final Uom? uom;

  const AddEditUomDialog({super.key, this.uom});

  @override
  State<AddEditUomDialog> createState() => _AddEditUomDialogState();
}

class _AddEditUomDialogState extends State<AddEditUomDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _symbolController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.uom?.name);
    _symbolController = TextEditingController(text: widget.uom?.symbol);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.uom == null ? 'Add Unit of Measure' : 'Edit Unit of Measure',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name (e.g. Meter)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol (e.g. m)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final uom = Uom(
        id: widget.uom?.id ?? const Uuid().v4(),
        name: _nameController.text,
        symbol: _symbolController.text,
      );

      if (widget.uom == null) {
        context.read<InventoryBloc>().add(AddUomEvent(uom));
      } else {
        context.read<InventoryBloc>().add(UpdateUomEvent(uom));
      }
      Navigator.pop(context);
    }
  }
}
