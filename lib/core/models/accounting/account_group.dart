import 'package:json_annotation/json_annotation.dart';

part 'account_group.g.dart';

enum AccountNature {
  @JsonValue('Assets')
  assets,
  @JsonValue('Liabilities')
  liabilities,
  @JsonValue('Income')
  income,
  @JsonValue('Expenses')
  expenses,
}

@JsonSerializable()
class AccountGroup {
  @JsonKey(name: 'group_id')
  final int? groupId;

  @JsonKey(name: 'group_name')
  final String? groupName;

  @JsonKey(
    name: 'parent_group_id',
    fromJson: _parentFromJson,
    toJson: _parentToJson,
  )
  final AccountGroup? parent;

  @JsonKey(name: 'nature')
  final AccountNature? nature;

  const AccountGroup({
    this.groupId,
    this.groupName,
    this.parent,
    this.nature,
  });

  // JSON converter helpers
  static AccountGroup? _parentFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return AccountGroup.fromJson(json);
    if (json is int) return AccountGroup(groupId: json);
    return null;
  }

  static dynamic _parentToJson(AccountGroup? parent) => parent?.groupId;

  factory AccountGroup.fromJson(Map<String, dynamic> json) =>
      _$AccountGroupFromJson(json);

  Map<String, dynamic> toJson() => _$AccountGroupToJson(this);

  AccountGroup copyWith({
    int? groupId,
    String? groupName,
    AccountGroup? parent,
    AccountNature? nature,
  }) {
    return AccountGroup(
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      parent: parent ?? this.parent,
      nature: nature ?? this.nature,
    );
  }
}
