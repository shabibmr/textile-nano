import 'package:json_annotation/json_annotation.dart';

part 'user_group.g.dart';

@JsonSerializable()
class UserGroup {
  @JsonKey(name: 'group_id')
  final int? groupId;

  @JsonKey(name: 'group_name')
  final String groupName;

  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'created_by')
  final int? createdBy;

  @JsonKey(name: 'modified_at')
  final DateTime? modifiedAt;

  @JsonKey(name: 'modified_by')
  final int? modifiedBy;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const UserGroup({
    this.groupId,
    required this.groupName,
    this.description,
    this.createdAt,
    this.createdBy,
    this.modifiedAt,
    this.modifiedBy,
    this.isActive = true,
  });

  factory UserGroup.fromJson(Map<String, dynamic> json) =>
      _$UserGroupFromJson(json);

  Map<String, dynamic> toJson() => _$UserGroupToJson(this);

  UserGroup copyWith({
    int? groupId,
    String? groupName,
    String? description,
    DateTime? createdAt,
    int? createdBy,
    DateTime? modifiedAt,
    int? modifiedBy,
    bool? isActive,
  }) {
    return UserGroup(
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      isActive: isActive ?? this.isActive,
    );
  }
}
