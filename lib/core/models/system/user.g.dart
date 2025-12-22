// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  userId: (json['user_id'] as num?)?.toInt(),
  userGroupId: (json['user_group_id'] as num?)?.toInt(),
  username: json['username'] as String,
  passwordHash: json['password_hash'] as String?,
  email: json['email'] as String?,
  primaryPhone: json['primary_phone'] as String?,
  fullName: json['full_name'] as String?,
  biometricId: json['biometric_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'user_id': instance.userId,
  'user_group_id': instance.userGroupId,
  'username': instance.username,
  'password_hash': instance.passwordHash,
  'email': instance.email,
  'primary_phone': instance.primaryPhone,
  'full_name': instance.fullName,
  'biometric_id': instance.biometricId,
  'created_at': instance.createdAt?.toIso8601String(),
  'is_active': instance.isActive,
};
