/// Data-driven style catalogue. Groups and options carry stable IDs so that
/// historical revisions remain valid even if labels or the available set change.
///
/// The default Kandoora catalogue matches the previous hard-coded enums.
class StyleOption {
  const StyleOption({
    required this.groupId,
    required this.id,
    required this.label,
  });

  final String groupId;
  final String id;
  final String label;
}

class StyleGroup {
  const StyleGroup({
    required this.id,
    required this.label,
    required this.options,
  });

  final String id;
  final String label;
  final List<StyleOption> options;

  StyleOption? optionById(String id) =>
      options.cast<StyleOption?>().firstWhere((o) => o?.id == id, orElse: () => null);
}

class StyleCatalogue {
  const StyleCatalogue({
    required this.id,
    required this.version,
    required this.name,
    required this.groups,
  });

  final String id;
  final int version;
  final String name;
  final List<StyleGroup> groups;

  StyleGroup? groupById(String id) =>
      groups.cast<StyleGroup?>().firstWhere((g) => g?.id == id, orElse: () => null);

  /// Validates a selection map against this catalogue.
  /// Unknown groups or options throw [FormatException].
  void validate(Map<String, String> values) {
    for (final entry in values.entries) {
      final group = groupById(entry.key);
      if (group == null) {
        throw FormatException('Unknown style group: ${entry.key}');
      }
      if (group.optionById(entry.value) == null) {
        throw FormatException('Unknown ${entry.key} style: ${entry.value}');
      }
    }
  }
}

/// Built-in catalogue that preserves the original Phase 1 options and IDs.
const kandooraCatalogue = StyleCatalogue(
  id: 'kandoora',
  version: 1,
  name: 'Kandoora',
  groups: [
    StyleGroup(
      id: 'neck',
      label: 'Neck',
      options: [
        StyleOption(groupId: 'neck', id: 'round_slit', label: 'Round slit'),
        StyleOption(groupId: 'neck', id: 'round_buttons', label: 'Round buttons'),
        StyleOption(groupId: 'neck', id: 'stand_collar', label: 'Stand collar'),
      ],
    ),
    StyleGroup(
      id: 'sleeve',
      label: 'Sleeve',
      options: [
        StyleOption(groupId: 'sleeve', id: 'plain', label: 'Plain'),
        StyleOption(groupId: 'sleeve', id: 'button_cuff', label: 'Button cuff'),
        StyleOption(groupId: 'sleeve', id: 'open', label: 'Open sleeve'),
      ],
    ),
    StyleGroup(
      id: 'pocket',
      label: 'Pocket',
      options: [
        StyleOption(groupId: 'pocket', id: 'side', label: 'Side pocket'),
        StyleOption(groupId: 'pocket', id: 'chest', label: 'Chest pocket'),
        StyleOption(groupId: 'pocket', id: 'both', label: 'Side + chest'),
        StyleOption(groupId: 'pocket', id: 'none', label: 'No pocket'),
      ],
    ),
    StyleGroup(
      id: 'tassel',
      label: 'Tassel',
      options: [
        StyleOption(groupId: 'tassel', id: 'removable', label: 'Removable'),
        StyleOption(groupId: 'tassel', id: 'fixed', label: 'Fixed'),
        StyleOption(groupId: 'tassel', id: 'none', label: 'No tassel'),
      ],
    ),
  ],
);
