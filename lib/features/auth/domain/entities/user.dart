import 'package:equatable/equatable.dart';

/// User entity representing authenticated user
class User extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final UserRole role;
  final List<Tenant> tenants;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.role,
    required this.tenants,
  });

  @override
  List<Object?> get props => [id, email, displayName, photoUrl, role, tenants];
}

/// User roles in the system
enum UserRole {
  admin,
  billing;

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.billing:
        return 'Billing/Counter';
    }
  }
}

/// Tenant entity representing a store/business
class Tenant extends Equatable {
  final String id;
  final String name;
  final String? logo;
  final bool isActive;

  const Tenant({
    required this.id,
    required this.name,
    this.logo,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, logo, isActive];
}
