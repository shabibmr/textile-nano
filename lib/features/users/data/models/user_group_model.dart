import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_group.dart';

part 'user_group_model.g.dart';

@JsonSerializable()
class UserGroupModel extends UserGroup {
  const UserGroupModel({
    required super.id,
    required super.name,
    super.description,
    super.isActive = true,
  });

  factory UserGroupModel.fromJson(Map<String, dynamic> json) =>
      _$UserGroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserGroupModelToJson(this);

  // Map from backend fields
  factory UserGroupModel.fromBackendJson(Map<String, dynamic> json) {
    return UserGroupModel(
      id: json['groupId'] as int,
      name: json['groupName'] as String,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toBackendJson() {
    return {
      if (id != 0) 'groupId': id,
      'groupName': name,
      'description': description,
      'isActive': isActive,
    };
  }
}
