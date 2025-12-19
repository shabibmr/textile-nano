import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

/// Authentication repository interface
abstract class AuthRepository {
  /// Sign in with email and password
  Future<Either<Failure, User>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  /// Sign in with Google OAuth
  Future<Either<Failure, User>> signInWithGoogle();

  /// Sign in with Apple OAuth
  Future<Either<Failure, User>> signInWithApple();

  /// Sign out current user
  Future<Either<Failure, void>> signOut();

  /// Get current authenticated user
  Future<Either<Failure, User?>> getCurrentUser();

  // Tenant management
  /// Get list of tenants associated with the current user
  Future<Either<Failure, List<Tenant>>> getUserTenants();

  /// Select tenant for multi-tenancy
  Future<Either<Failure, void>> selectTenant(String tenantId);

  /// Check if user is authenticated
  Future<bool> isAuthenticated();
}
