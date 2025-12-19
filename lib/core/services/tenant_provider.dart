import 'package:injectable/injectable.dart';

/// Provides the current tenant context throughout the application
/// Synced with Firebase user document
@singleton
class TenantProvider {
  String? _currentTenantId;

  /// Get the current tenant ID
  String? get currentTenantId => _currentTenantId;

  /// Check if a tenant is selected
  bool get hasTenant => _currentTenantId != null;

  /// Set the current tenant
  void setTenant(String tenantId) {
    _currentTenantId = tenantId;
  }

  /// Clear the current tenant
  void clearTenant() {
    _currentTenantId = null;
  }

  /// Get tenant ID or throw if not set
  String requireTenantId() {
    if (_currentTenantId == null) {
      throw Exception('No tenant selected');
    }
    return _currentTenantId!;
  }
}
