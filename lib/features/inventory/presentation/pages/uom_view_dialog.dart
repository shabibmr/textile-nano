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
    // Just the content. Parent (PopupEditor) provides the shell/title.
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  uom.symbol.isNotEmpty
                      ? uom.symbol.substring(0, 1).toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    uom.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    'Symbol: ${uom.symbol}',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () {
                  // Close View
                  Navigator.pop(context);
                  // Open Edit
                  _showEditor(context);
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditor(BuildContext context) {
    // We need to re-provide the bloc because the dialog is a new route
    final bloc = context.read<InventoryBloc>();
    PopupEditor.show(
      context: context,
      title: 'Edit UOM',
      child: BlocProvider.value(
        value: bloc,
        child: UomEditorDialog(uom: uom),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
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
              context.read<InventoryBloc>().add(DeleteUomEvent(uom.id));
              Navigator.pop(diagContext); // Close delete confirm
              Navigator.pop(context); // Close view dialog
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
