import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/tax_master.dart';
import '../bloc/inventory_bloc.dart';

class TaxListView extends StatefulWidget {
  const TaxListView({super.key});

  @override
  State<TaxListView> createState() => _TaxListViewState();
}

class _TaxListViewState extends State<TaxListView> {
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
              hintText: 'Search taxes...',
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
              final taxes = state.taxes.where((tax) {
                final name = tax.taxName?.toLowerCase() ?? '';
                return _searchQuery.isEmpty || name.contains(_searchQuery);
              }).toList();
              if (taxes.isEmpty) {
                return const Center(child: Text('No taxes yet.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: taxes.length,
                itemBuilder: (context, index) {
                  final tax = taxes[index];
                  final rate = tax.taxRate;
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.percent)),
                      title: Text(tax.taxName ?? 'Unnamed'),
                      subtitle: Text(rate == null ? 'No rate' : '$rate%'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _edit(context, tax),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(context, tax),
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

  void _edit(BuildContext context, TaxMaster tax) {
    final key = GlobalKey<TaxEditorState>();
    PopupEditor.show(
      context: context,
      title: 'Edit Tax',
      onSave: () => key.currentState?.save(),
      child: BlocProvider.value(
        value: context.read<InventoryBloc>(),
        child: TaxEditor(key: key, tax: tax),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TaxMaster tax) {
    final id = tax.id;
    if (id == null) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Tax'),
        content: Text('Delete ${tax.taxName ?? 'this tax'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<InventoryBloc>().add(DeleteTaxEvent('$id'));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class TaxEditor extends StatefulWidget {
  final TaxMaster? tax;

  const TaxEditor({super.key, this.tax});

  @override
  State<TaxEditor> createState() => TaxEditorState();
}

class TaxEditorState extends State<TaxEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _rateController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.tax?.taxName);
    _rateController = TextEditingController(
      text: widget.tax?.taxRate?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tax = TaxMaster(
      id: widget.tax?.id,
      taxName: _nameController.text.trim(),
      taxRate: double.parse(_rateController.text.trim()),
    );
    final bloc = context.read<InventoryBloc>();
    if (widget.tax == null) {
      bloc.add(AddTaxEvent(tax));
    } else {
      bloc.add(UpdateTaxEvent(tax));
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
              labelText: 'Tax name',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _rateController,
            decoration: const InputDecoration(
              labelText: 'Rate %',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final rate = double.tryParse(value?.trim() ?? '');
              if (rate == null) return 'Enter a rate';
              return null;
            },
          ),
        ],
      ),
    );
  }
}
