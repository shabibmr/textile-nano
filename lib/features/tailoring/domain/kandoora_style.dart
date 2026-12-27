/// Stable groups for the Kandoora style selection. These are separate from
/// numeric measurement fields and can be persisted with a measurement revision.
enum KandooraStyleGroup {
  neck('neck', 'Neck'),
  sleeve('sleeve', 'Sleeve'),
  pocket('pocket', 'Pocket'),
  tassel('tassel', 'Tassel');

  const KandooraStyleGroup(this.id, this.label);
  final String id;
  final String label;

  Iterable<KandooraStyleOption> get options =>
      KandooraStyleOption.values.where((option) => option.group == this);
}

/// An initial illustrative catalogue, not an exhaustive or mandatory set of
/// tailoring conventions. IDs are stable; labels and catalogue can evolve.
enum KandooraStyleOption {
  roundSlit(KandooraStyleGroup.neck, 'round_slit', 'Round slit'),
  roundButtons(KandooraStyleGroup.neck, 'round_buttons', 'Round buttons'),
  standCollar(KandooraStyleGroup.neck, 'stand_collar', 'Stand collar'),
  plainSleeve(KandooraStyleGroup.sleeve, 'plain', 'Plain'),
  buttonCuff(KandooraStyleGroup.sleeve, 'button_cuff', 'Button cuff'),
  openSleeve(KandooraStyleGroup.sleeve, 'open', 'Open sleeve'),
  sidePocket(KandooraStyleGroup.pocket, 'side', 'Side pocket'),
  chestPocket(KandooraStyleGroup.pocket, 'chest', 'Chest pocket'),
  bothPockets(KandooraStyleGroup.pocket, 'both', 'Side + chest'),
  noPocket(KandooraStyleGroup.pocket, 'none', 'No pocket'),
  removableTassel(KandooraStyleGroup.tassel, 'removable', 'Removable'),
  fixedTassel(KandooraStyleGroup.tassel, 'fixed', 'Fixed'),
  noTassel(KandooraStyleGroup.tassel, 'none', 'No tassel');

  const KandooraStyleOption(this.group, this.id, this.label);
  final KandooraStyleGroup group;
  final String id;
  final String label;
}

/// An immutable snapshot. Missing means not specified; 'none' is an explicit
/// customer choice for pockets or tassels.
class KandooraStyle {
  const KandooraStyle.empty() : selections = const {};

  KandooraStyle(Map<KandooraStyleGroup, KandooraStyleOption> selections)
      : selections = Map.unmodifiable(selections) {
    if (this.selections.entries.any((entry) => entry.key != entry.value.group)) {
      throw ArgumentError('Style option belongs to a different group');
    }
  }

  final Map<KandooraStyleGroup, KandooraStyleOption> selections;

  KandooraStyleOption? selectionFor(KandooraStyleGroup group) =>
      selections[group];

  KandooraStyle withSelection(
    KandooraStyleGroup group,
    KandooraStyleOption? option,
  ) {
    if (option != null && option.group != group) {
      throw ArgumentError('Style option belongs to a different group');
    }
    final next = {...selections};
    if (option == null) {
      next.remove(group);
    } else {
      next[group] = option;
    }
    return KandooraStyle(next);
  }

  bool sameAs(KandooraStyle other) =>
      selections.length == other.selections.length &&
      selections.entries.every((entry) => other.selections[entry.key] == entry.value);

  /// Transport representation for a future authenticated persistence adapter.
  Map<String, String> toValues() => Map.unmodifiable({
    for (final entry in selections.entries) entry.key.id: entry.value.id,
  });

  factory KandooraStyle.fromValues(Map<String, String> values) {
    final selections = <KandooraStyleGroup, KandooraStyleOption>{};
    for (final entry in values.entries) {
      // Reject unknown groups/options instead of silently changing a saved
      // design preference to something else.
      final group = KandooraStyleGroup.values.firstWhere(
        (group) => group.id == entry.key,
        orElse: () => throw FormatException('Unknown style group: ${entry.key}'),
      );
      final option = group.options.firstWhere(
        (option) => option.id == entry.value,
        orElse: () => throw FormatException('Unknown ${entry.key} style: ${entry.value}'),
      );
      selections[group] = option;
    }
    return KandooraStyle(selections);
  }
}
