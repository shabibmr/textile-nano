import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/popup_editor.dart';
import '../../domain/entities/uom.dart';
import '../bloc/inventory_bloc.dart';
import 'uom_editor_dialog.dart';

class UomViewDialog extends StatelessWidget {
  final Uom uom;

  const UomViewDialog({super.key, required this.uom});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow(context, 'Name', uom.name),
          const SizedBox(height: 16),
          _buildDetailRow(context, 'Symbol', uom.symbol),
          const SizedBox(height: 16),
          _buildDetailRow(context, 'Decimal Points', uom.decimalPoints.toString()),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _onEdit(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const Divider(),
      ],
    );
  }

  void _onEdit(BuildContext context) {
    final bloc = context.read<InventoryBloc>();
    Navigator.pop(context); // Close View dialog
    final uomKey = GlobalKey<UomEditorDialogState>();
    PopupEditor.show(
      context: context,
      title: 'Edit UOM',
      onSave: () => uomKey.currentState?.save(),
      child: BlocProvider.value(
        value: bloc,
        child: UomEditorDialog(key: uomKey, uom: uom),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final bloc = context.read<InventoryBloc>();
    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        title: const Text('Delete UOM'),
        content: Text('Are you sure you want to delete ${uom.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(diagContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              bloc.add(DeleteUomEvent(uom.id.toString()));
              Navigator.pop(diagContext); // Close Alert
              Navigator.pop(context); // Close View dialog
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
