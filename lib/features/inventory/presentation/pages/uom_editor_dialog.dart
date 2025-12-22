import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  late int _decimalPoints;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.uom?.name);
    _symbolController = TextEditingController(text: widget.uom?.symbol);
    _decimalPoints = widget.uom?.decimalPoints ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Unit Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _symbolController,
              decoration: const InputDecoration(
                labelText: 'Symbol',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _decimalPoints,
              decoration: const InputDecoration(
                labelText: 'Decimal Points',
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                5,
                (i) => DropdownMenuItem(value: i, child: Text('$i')),
              ),
              onChanged: (v) => setState(() => _decimalPoints = v ?? 0),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(widget.uom == null ? 'Create UOM' : 'Update UOM'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final uom = Uom(
        id: widget.uom?.id,
        name: _nameController.text,
        symbol: _symbolController.text,
        decimalPoints: _decimalPoints,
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
