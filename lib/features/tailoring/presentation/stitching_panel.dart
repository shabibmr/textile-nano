import 'package:flutter/material.dart';
import '../domain/stitching_service.dart';

/// Compact panel for selecting stitching services and showing the running total.
class StitchingPanel extends StatelessWidget {
  const StitchingPanel({
    super.key,
    required this.selection,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  final StitchingSelection selection;
  final bool enabled;
  final void Function(StitchingService) onAdd;
  final void Function(String id) onRemove;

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
            subtitle: Text('${(service.basePrice / 100).toStringAsFixed(2)}'),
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
            for (final service in defaultStitchingServices)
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
      ],
    );
  }
}
