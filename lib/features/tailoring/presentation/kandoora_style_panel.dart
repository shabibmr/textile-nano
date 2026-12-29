import 'package:flutter/material.dart';
import '../domain/kandoora_style.dart';
import '../domain/style_catalogue.dart';

/// Compact style controls driven by a [StyleCatalogue].
/// Missing selection is distinct from an explicit 'none' option.
class KandooraStylePanel extends StatelessWidget {
  const KandooraStylePanel({
    super.key,
    required this.style,
    required this.catalogue,
    required this.enabled,
    required this.onChanged,
    this.onAddOption,
    this.onReuseStyle,
  });

  final KandooraStyle style;
  final StyleCatalogue catalogue;
  final bool enabled;
  final void Function(String groupId, String? optionId) onChanged;
  final void Function(String groupId)? onAddOption;
  final VoidCallback? onReuseStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${catalogue.name} styles', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final group in catalogue.groups)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _StylePicker(
              group: group,
              selectionId: style.toValues()[group.id],
              enabled: enabled,
              onChanged: (optionId) => onChanged(group.id, optionId),
              onAdd: onAddOption == null ? null : () => onAddOption!(group.id),
            ),
          ),
        if (onReuseStyle != null)
          TextButton.icon(
            key: const ValueKey('reuse-style'),
            onPressed: enabled ? onReuseStyle : null,
            icon: const Icon(Icons.history, size: 17),
            label: const Text('Use previous style'),
          ),
      ],
    );
  }
}

class _StylePicker extends StatelessWidget {
  const _StylePicker({
    required this.group,
    required this.selectionId,
    required this.enabled,
    required this.onChanged,
    this.onAdd,
  });

  final StyleGroup group;
  final String? selectionId;
  final bool enabled;
  final ValueChanged<String?> onChanged;
  final VoidCallback? onAdd;

  StyleOption? get selection =>
      selectionId == null ? null : group.optionById(selectionId!);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      key: ValueKey('style-${group.id}'),
      tooltip: 'Choose ${group.label.toLowerCase()} style',
      enabled: enabled,
      initialValue: selectionId ?? 'unspecified',
      onSelected: (id) {
        if (id == 'add') {
          onAdd?.call();
        } else {
          onChanged(id == 'unspecified' ? null : id);
        }
      },
      itemBuilder: (context) => [
        for (final option in group.options)
          PopupMenuItem(
            key: ValueKey('style-${group.id}-${option.id}'),
            value: option.id,
            height: 62,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KandooraStyleThumbnail(groupId: group.id, optionId: option.id),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: Text(option.label),
                ),
                if (option.id == selectionId) const Icon(Icons.check, size: 18),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'unspecified', child: Text('Not specified')),
        if (onAdd != null)
          PopupMenuItem(
            key: ValueKey('style-${group.id}-add'),
            value: 'add',
            child: const Text('Add a style'),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outlineVariant),
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            KandooraStyleThumbnail(
              groupId: group.id,
              optionId: selectionId,
              compact: true,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(group.label, style: theme.textTheme.labelSmall),
                  Text(
                    selection?.label ??
                        (selectionId == null ? 'Not specified' : selectionId!),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selection == null
                          ? theme.colorScheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Thumbnail painter. Known option IDs still use the original close-up drawings.
/// Unknown groups fall back to a neutral outline.
class KandooraStyleThumbnail extends StatelessWidget {
  const KandooraStyleThumbnail({
    super.key,
    required this.groupId,
    required this.optionId,
    this.compact = false,
  });

  final String groupId;
  final String? optionId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(5),
        ),
        child: CustomPaint(
          size: compact ? const Size(43, 38) : const Size(66, 52),
          painter: _StyleThumbnailPainter(
            groupId,
            optionId,
            scheme.onSurfaceVariant,
            scheme.primary,
            scheme.surface,
          ),
        ),
      ),
    );
  }
}

class _StyleThumbnailPainter extends CustomPainter {
  const _StyleThumbnailPainter(
    this.groupId,
    this.optionId,
    this.outline,
    this.accent,
    this.fabric,
  );
  final String groupId;
  final String? optionId;
  final Color outline;
  final Color accent;
  final Color fabric;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 66, size.height / 52);
    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final selected = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = fabric;

    // Map known IDs back to the original drawing logic.
    final option = _optionFromId(groupId, optionId);

    switch (groupId) {
      case 'neck':
      case 'tassel':
        final yoke = Path()
          ..moveTo(7, 46)
          ..lineTo(10, 19)
          ..lineTo(23, 11)
          ..quadraticBezierTo(33, 21, 43, 11)
          ..lineTo(56, 19)
          ..lineTo(59, 46)
          ..close();
        canvas.drawPath(yoke, fill);
        canvas.drawPath(yoke, line);
        canvas.drawPath(
          Path()
            ..moveTo(23, 11)
            ..quadraticBezierTo(33, 26, 43, 11),
          selected,
        );
        canvas.drawLine(const Offset(33, 21), const Offset(33, 32), selected);
        if (option == KandooraStyleOption.standCollar) {
          canvas.drawPath(
            Path()
              ..moveTo(23, 11)
              ..lineTo(23, 5)
              ..quadraticBezierTo(33, 10, 43, 5)
              ..lineTo(43, 11),
            selected,
          );
        } else if (option == KandooraStyleOption.roundButtons) {
          for (final y in [24.0, 29.0, 34.0]) {
            canvas.drawCircle(Offset(35, y), 1.35, selected);
          }
        } else if (option == KandooraStyleOption.removableTassel ||
            option == KandooraStyleOption.fixedTassel) {
          if (option == KandooraStyleOption.removableTassel) {
            canvas.drawCircle(const Offset(33, 23), 2.5, selected);
          }
          canvas.drawPath(
            Path()
              ..moveTo(33, 26)
              ..quadraticBezierTo(40, 35, 38, 41)
              ..lineTo(38, 46),
            selected,
          );
          canvas.drawPath(
            Path()
              ..moveTo(38, 41)
              ..lineTo(35, 48)
              ..lineTo(41, 48)
              ..close(),
            selected,
          );
        }
        break;
      case 'sleeve':
        final open = option == KandooraStyleOption.openSleeve;
        final sleeve = Path()
          ..moveTo(21, 5)
          ..lineTo(43, 5)
          ..lineTo(open ? 54 : 45, 43)
          ..quadraticBezierTo(33, open ? 49 : 46, open ? 11 : 21, 43)
          ..close();
        canvas.drawPath(sleeve, fill);
        canvas.drawPath(sleeve, line);
        if (option == KandooraStyleOption.buttonCuff) {
          canvas.drawLine(const Offset(20, 33), const Offset(44, 33), selected);
          canvas.drawCircle(const Offset(39, 40), 2, selected);
        } else if (open) {
          canvas.drawPath(
            Path()
              ..moveTo(12, 40)
              ..quadraticBezierTo(33, 46, 53, 40),
            selected,
          );
        } else {
          canvas.drawPath(
            Path()
              ..moveTo(21, 39)
              ..quadraticBezierTo(33, 42, 45, 39),
            selected,
          );
        }
        break;
      case 'pocket':
        final torso = Path()
          ..moveTo(13, 48)
          ..lineTo(17, 14)
          ..lineTo(25, 7)
          ..quadraticBezierTo(33, 16, 41, 7)
          ..lineTo(49, 14)
          ..lineTo(53, 48)
          ..close();
        canvas.drawPath(torso, fill);
        canvas.drawPath(torso, line);
        canvas.drawLine(const Offset(33, 15), const Offset(33, 26), line);
        if (option == KandooraStyleOption.chestPocket ||
            option == KandooraStyleOption.bothPockets) {
          canvas.drawPath(
            Path()
              ..moveTo(37, 21)
              ..lineTo(46, 21)
              ..lineTo(46, 30)
              ..lineTo(42, 33)
              ..lineTo(37, 30)
              ..close(),
            selected,
          );
        }
        if (option == KandooraStyleOption.sidePocket ||
            option == KandooraStyleOption.bothPockets) {
          canvas.drawLine(const Offset(17, 35), const Offset(19, 44), selected);
          canvas.drawLine(const Offset(49, 35), const Offset(47, 44), selected);
        }
        break;
      default:
        // Neutral fallback for future catalogue entries.
        canvas.drawRect(const Rect.fromLTWH(8, 8, 50, 36), fill);
        canvas.drawRect(const Rect.fromLTWH(8, 8, 50, 36), line);
        canvas.drawLine(const Offset(8, 26), const Offset(58, 26), selected);
    }
    canvas.restore();
  }

  KandooraStyleOption? _optionFromId(String groupId, String? id) {
    if (id == null) return null;
    try {
      return KandooraStyleGroup.values
          .firstWhere((g) => g.id == groupId)
          .options
          .firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  bool shouldRepaint(covariant _StyleThumbnailPainter oldDelegate) =>
      groupId != oldDelegate.groupId ||
      optionId != oldDelegate.optionId ||
      outline != oldDelegate.outline ||
      accent != oldDelegate.accent ||
      fabric != oldDelegate.fabric;
}
