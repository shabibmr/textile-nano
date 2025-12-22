import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: 'user_id')
  final int? userId;

  @JsonKey(name: 'user_group_id')
  final int? userGroupId;

  @JsonKey(name: 'username')
  final String username;

  @JsonKey(name: 'password_hash')
  final String? passwordHash;

  @JsonKey(name: 'email')
  final String? email;

  @JsonKey(name: 'primary_phone')
  final String? primaryPhone;

  @JsonKey(name: 'full_name')
  final String? fullName;

  @JsonKey(name: 'biometric_id')
  final String? biometricId;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'is_active')
  final bool isActive;

  const User({
    this.userId,
    this.userGroupId,
    required this.username,
    this.passwordHash,
    this.email,
    this.primaryPhone,
    this.fullName,
    this.biometricId,
    this.createdAt,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    int? userId,
    int? userGroupId,
    String? username,
    String? passwordHash,
    String? email,
    String? primaryPhone,
    String? fullName,
    String? biometricId,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return User(
      userId: userId ?? this.userId,
      userGroupId: userGroupId ?? this.userGroupId,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      email: email ?? this.email,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      fullName: fullName ?? this.fullName,
      biometricId: biometricId ?? this.biometricId,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
