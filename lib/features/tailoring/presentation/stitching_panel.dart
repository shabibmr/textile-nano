import 'package:flutter/material.dart';
import '../domain/stitching_service.dart';

/// Compact panel for selecting stitching services and showing the running total.
class StitchingPanel extends StatelessWidget {
  const StitchingPanel({
    super.key,
    required this.selection,
    required this.available,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
    this.onEditPrices,
  });

  final StitchingSelection selection;
  final List<StitchingService> available;
  final bool enabled;
  final void Function(StitchingService) onAdd;
  final void Function(String id) onRemove;
  final VoidCallback? onEditPrices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Stitching services', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (selection.isEmpty)
          Text('None selected', style: theme.textTheme.bodySmall),
        for (final service in selection.services)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(service.name),
            subtitle: Text((service.basePrice / 100).toStringAsFixed(2)),
            trailing: IconButton(
              icon: const Icon(Icons.remove_circle_outline, size: 18),
              onPressed: enabled ? () => onRemove(service.id) : null,
            ),
          ),
        if (selection.totalPrice > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Total: ${(selection.totalPrice / 100).toStringAsFixed(2)}',
              style: theme.textTheme.labelLarge,
            ),
          ),
        const SizedBox(height: 6),
        PopupMenuButton<StitchingService>(
          enabled: enabled,
          onSelected: onAdd,
          itemBuilder: (context) => [
            for (final service in available)
              if (!selection.services.any((s) => s.id == service.id))
                PopupMenuItem(
                  value: service,
                  child: Text(
                    '${service.name} (${(service.basePrice / 100).toStringAsFixed(2)})',
                  ),
                ),
          ],
          // The button is only the menu's face; taps must reach PopupMenuButton.
          child: IgnorePointer(
            child: OutlinedButton.icon(
              onPressed: enabled ? () {} : null,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add service'),
            ),
          ),
        ),
        if (onEditPrices != null)
          TextButton(
            onPressed: enabled ? onEditPrices : null,
            child: const Text('Edit prices'),
          ),
      ],
    );
  }
}

/// Edits the shop's stitching price list. Prices are entered in major units
/// and stored as the smallest currency unit. Returns null when cancelled.
Future<List<StitchingService>?> showStitchingPriceEditor(
  BuildContext context,
  List<StitchingService> services,
) {
  final rows = [
    for (final service in services)
      (
        id: service.id,
        name: TextEditingController(text: service.name),
        price: TextEditingController(
          text: (service.basePrice / 100).toStringAsFixed(2),
        ),
      ),
  ];
  return showDialog<List<StitchingService>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Stitching prices'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'These prices are recorded on the measurement. The tailor bill still uses the stitching rate on the work order.',
              ),
              const SizedBox(height: 12),
              for (final row in rows)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: row.name,
                        decoration: const InputDecoration(labelText: 'Service'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: row.price,
                        decoration: const InputDecoration(labelText: 'Price'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() {
                    rows.add((
                      id: 'svc_${rows.length + 1}',
                      name: TextEditingController(),
                      price: TextEditingController(text: '0.00'),
                    ));
                  }),
                  child: const Text('Add a service'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final next = <StitchingService>[];
              final names = <String>{};
              for (final row in rows) {
                final name = row.name.text.trim();
                final major = double.tryParse(row.price.text.trim());
                if (name.isEmpty ||
                    name.length > 40 ||
                    major == null ||
                    major < 0 ||
                    major > 1000000) {
                  return;
                }
                if (!names.add(name.toLowerCase())) return;
                final fils = (major * 100).round();
                next.add(
                  StitchingService(id: row.id, name: name, basePrice: fils),
                );
              }
              if (next.isEmpty) return;
              Navigator.pop(context, next);
            },
            child: const Text('Save prices'),
          ),
        ],
      ),
    ),
  );
}
