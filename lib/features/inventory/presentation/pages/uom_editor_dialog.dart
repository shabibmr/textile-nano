import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';

class UomEditorDialog extends StatefulWidget {
  final Uom? uom;

  const UomEditorDialog({super.key, this.uom});

  @override
  State<UomEditorDialog> createState() => _UomEditorDialogState();
}

class _UomEditorDialogState extends State<UomEditorDialog> {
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
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Just the form content. Parent (PopupEditor or Dialog) provides the shell.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name (e.g. Meter)',
                border: OutlineInputBorder(),
                helperText: 'Top-level name, e.g., Kilogram, Piece',
              ),
              validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol (e.g. m)',
                border: OutlineInputBorder(),
                helperText: 'Short abbreviation, e.g., kg, pc',
              ),
              validator: (v) => v?.trim().isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final uom = Uom(
        id: widget.uom?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        symbol: _symbolController.text.trim(),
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
