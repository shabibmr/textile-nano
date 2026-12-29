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
/// customer choice for pockets or tassels. A shop-added option is stored by
/// id (`custom_…`) beside the built-in selections.
class KandooraStyle {
  const KandooraStyle.empty() : selections = const {}, extras = const {};

  KandooraStyle(
    Map<KandooraStyleGroup, KandooraStyleOption> selections, [
    Map<String, String> extras = const {},
  ]) : selections = Map.unmodifiable(selections),
       extras = Map.unmodifiable(extras) {
    if (this.selections.entries.any(
      (entry) => entry.key != entry.value.group,
    )) {
      throw ArgumentError('Style option belongs to a different group');
    }
    for (final entry in this.extras.entries) {
      final known = KandooraStyleGroup.values.any(
        (group) => group.id == entry.key,
      );
      final custom = RegExp(r'^custom_[a-z0-9_]{1,32}$').hasMatch(entry.value);
      if (!known ||
          !custom ||
          this.selections.keys.any((group) => group.id == entry.key)) {
        throw FormatException('Unknown style option: ${entry.key}');
      }
    }
  }

  final Map<KandooraStyleGroup, KandooraStyleOption> selections;

  /// Group id to a shop-added option id. Never overlaps [selections].
  final Map<String, String> extras;

  KandooraStyleOption? selectionFor(KandooraStyleGroup group) =>
      selections[group];

  String? optionIdFor(KandooraStyleGroup group) =>
      selections[group]?.id ?? extras[group.id];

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
    return KandooraStyle(next, {...extras}..remove(group.id));
  }

  /// [optionId] is a built-in id or a `custom_…` id. Null clears the group.
  KandooraStyle withOptionId(String groupId, String? optionId) {
    final group = KandooraStyleGroup.values
        .cast<KandooraStyleGroup?>()
        .firstWhere((group) => group?.id == groupId, orElse: () => null);
    if (group == null) throw FormatException('Unknown style group: $groupId');
    if (optionId == null) return withSelection(group, null);
    for (final option in group.options) {
      if (option.id == optionId) return withSelection(group, option);
    }
    if (!RegExp(r'^custom_[a-z0-9_]{1,32}$').hasMatch(optionId)) {
      throw FormatException('Unknown $groupId style: $optionId');
    }
    final next = {...selections}..remove(group);
    return KandooraStyle(next, {...extras, groupId: optionId});
  }

  bool sameAs(KandooraStyle other) {
    final values = toValues();
    final rest = other.toValues();
    return values.length == rest.length &&
        values.entries.every((entry) => rest[entry.key] == entry.value);
  }

  /// Transport representation. Built-in and custom option ids share one map.
  Map<String, String> toValues() => Map.unmodifiable({
    for (final entry in selections.entries) entry.key.id: entry.value.id,
    ...extras,
  });

  factory KandooraStyle.fromValues(Map<String, String> values) {
    var style = const KandooraStyle.empty();
    for (final entry in values.entries) {
      style = style.withOptionId(entry.key, entry.value);
    }
    return style;
  }
}
