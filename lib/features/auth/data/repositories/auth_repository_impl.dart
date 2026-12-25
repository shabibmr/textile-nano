import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/tenant_provider.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SharedPreferences _sharedPreferences;
  final TenantProvider _tenantProvider;

  AuthRepositoryImpl(
    this._remoteDataSource,
    this._sharedPreferences,
    this._tenantProvider,
  );

  @override
  Future<Either<Failure, User>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await _remoteDataSource.signInWithEmailPassword(
        email: email,
        password: password,
      );

      await _sharedPreferences.setString(AppConstants.keyUserId, userModel.id);
      final token = _remoteDataSource.lastToken;
      if (token != null) {
        await _sharedPreferences.setString(AppConstants.keyAccessToken, token);
      }

      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('An unexpected error occurred during sign in'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithGoogle() async {
    try {
      final userModel = await _remoteDataSource.signInWithGoogle();

      // Store user ID for session persistence
      await _sharedPreferences.setString(AppConstants.keyUserId, userModel.id);

      return Right(userModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Google sign in failed'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithApple() async {
    try {
      final userModel = await _remoteDataSource.signInWithApple();

      // Store user ID for session persistence
      await _sharedPreferences.setString(AppConstants.keyUserId, userModel.id);

      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Apple sign in failed'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      await _sharedPreferences.remove(AppConstants.keyAccessToken);
      await _sharedPreferences.remove(AppConstants.keyUserId);
      _tenantProvider.clearTenant();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to sign out'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final userModel = await _remoteDataSource.getCurrentUser();
      if (userModel == null) return const Right(null);
      return Right(userModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to fetch user data'));
    }
  }

  @override
  Future<Either<Failure, void>> selectTenant(String tenantId) async {
    try {
      // In REST, we store it locally and it gets included in headers by DioClient
      _tenantProvider.setTenant(tenantId);
      await _sharedPreferences.setString(AppConstants.keyTenantId, tenantId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to select organization'));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final userId = _sharedPreferences.getString(AppConstants.keyUserId);
    return userId != null;
  }

  @override
  Future<Either<Failure, List<Tenant>>> getUserTenants() async {
    try {
      final user = await _remoteDataSource.getCurrentUser();
      if (user == null) return Left(AuthFailure('Not authenticated'));
      return Right(user.tenants.map((t) => t.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure('Failed to fetch organizations'));
    }
  }
}
