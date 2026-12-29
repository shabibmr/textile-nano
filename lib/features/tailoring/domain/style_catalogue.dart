/// Style catalogue with stable group and option IDs.
///
/// Built-in Kandoora options match the drawing enums. A shop-added option
/// uses an id that starts with `custom_` and is drawn by name.
class StyleOption {
  const StyleOption({
    required this.groupId,
    required this.id,
    required this.label,
    this.custom = false,
  });

  final String groupId;
  final String id;
  final String label;
  final bool custom;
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

  StyleOption? optionById(String id) => options.cast<StyleOption?>().firstWhere(
    (o) => o?.id == id,
    orElse: () => null,
  );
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

  StyleGroup? groupById(String id) => groups.cast<StyleGroup?>().firstWhere(
    (g) => g?.id == id,
    orElse: () => null,
  );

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

  /// Inserts a stored option without changing [version].
  StyleCatalogue withOption(StyleOption option, {int? version}) {
    final group = groupById(option.groupId);
    if (group == null) {
      throw FormatException('Unknown style group: ${option.groupId}');
    }
    final label = option.label.trim();
    if (label.isEmpty || label.length > 40) {
      throw FormatException('Style option needs a name.');
    }
    if (group.optionById(option.id) != null ||
        group.options.any(
          (item) => item.label.toLowerCase() == label.toLowerCase(),
        )) {
      throw FormatException('Style option already exists: $label');
    }
    return StyleCatalogue(
      id: id,
      version: version ?? this.version,
      name: name,
      groups: [
        for (final item in groups)
          if (item.id != option.groupId)
            item
          else
            StyleGroup(
              id: item.id,
              label: item.label,
              options: [
                ...item.options,
                StyleOption(
                  groupId: option.groupId,
                  id: option.id,
                  label: label,
                  custom: option.custom,
                ),
              ],
            ),
      ],
    );
  }

  /// Adds a shop option and records a new catalogue version.
  StyleCatalogue addOption(String groupId, String label) {
    final group = groupById(groupId);
    if (group == null) throw FormatException('Unknown style group: $groupId');
    return withOption(
      StyleOption(
        groupId: groupId,
        id: customOptionId(group.options.map((option) => option.id), label),
        label: label,
        custom: true,
      ),
      version: version + 1,
    );
  }
}

/// Stable id for a shop-added option. Matches the server.
String customOptionId(Iterable<String> taken, String label) {
  var slug = label.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  slug = slug.replaceAll(RegExp(r'^_+|_+$'), '');
  if (slug.isEmpty) slug = 'option';
  if (slug.length > 24) slug = slug.substring(0, 24);
  var id = 'custom_$slug';
  var n = 2;
  final used = taken.toSet();
  while (used.contains(id)) {
    id = 'custom_${slug}_$n';
    n += 1;
  }
  return id;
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
        StyleOption(
          groupId: 'neck',
          id: 'round_buttons',
          label: 'Round buttons',
        ),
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
