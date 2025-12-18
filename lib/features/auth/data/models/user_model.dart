import '../../domain/entities/user.dart';

/// User model for data layer
class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String role;
  final List<TenantModel> tenants;

  UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.role,
    required this.tenants,
  });

  /// Convert model to domain entity
  User toEntity() {
    return User(
      id: id,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      role: _parseRole(role),
      tenants: tenants.map((t) => t.toEntity()).toList(),
    );
  }

  /// Parse role string to enum
  UserRole _parseRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'billing':
        return UserRole.billing;
      default:
        return UserRole.billing;
    }
  }

  /// Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      role: json['role'] as String,
      tenants:
          (json['tenants'] as List<dynamic>?)
              ?.map((t) => TenantModel.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'tenants': tenants.map((t) => t.toJson()).toList(),
    };
  }
}

/// Tenant model for data layer
class TenantModel {
  final String id;
  final String name;
  final String? logo;
  final bool isActive;

  TenantModel({
    required this.id,
    required this.name,
    this.logo,
    this.isActive = true,
  });

  /// Convert model to domain entity
  Tenant toEntity() {
    return Tenant(id: id, name: name, logo: logo, isActive: isActive);
  }

  /// Create from JSON
  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logo: json['logo'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'logo': logo, 'isActive': isActive};
  }
}
