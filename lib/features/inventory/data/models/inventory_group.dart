import 'package:json_annotation/json_annotation.dart';

part 'inventory_group.g.dart';

@JsonSerializable()
class InventoryGroup {
  @JsonKey(name: 'group_id')
  final int? groupId;

  @JsonKey(name: 'group_name')
  final String? groupName;

  @JsonKey(
    name: 'parent_group_id',
    fromJson: _parentFromJson,
    toJson: _parentToJson,
  )
  final InventoryGroup? parent;

  const InventoryGroup({
    this.groupId,
    this.groupName,
    this.parent,
  });

  // JSON converter helpers
  static InventoryGroup? _parentFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return InventoryGroup.fromJson(json);
    if (json is int) return InventoryGroup(groupId: json);
    return null;
  }

  static dynamic _parentToJson(InventoryGroup? parent) => parent?.groupId;

  factory InventoryGroup.fromJson(Map<String, dynamic> json) =>
      _$InventoryGroupFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryGroupToJson(this);

  InventoryGroup copyWith({
    int? groupId,
    String? groupName,
    InventoryGroup? parent,
  }) {
    return InventoryGroup(
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      parent: parent ?? this.parent,
    );
  }
}
