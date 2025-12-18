import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPreferences sharedPreferences;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPreferences,
  });

  @override
  Future<Either<Failure, User>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await remoteDataSource.signInWithEmailPassword(
        email: email,
        password: password,
      );

      // Store user data
      await _storeUserData(userModel.id);

      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to sign in'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithGoogle() async {
    try {
      final userModel = await remoteDataSource.signInWithGoogle();

      // Store user data
      await _storeUserData(userModel.id);

      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to sign in with Google'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithApple() async {
    // TODO: Implement Apple Sign In for web
    return Left(AuthFailure('Apple Sign In not yet implemented'));
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();

      // Clear stored data
      await _clearUserData();

      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to sign out'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();

      if (userModel == null) {
        return const Right(null);
      }

      return Right(userModel.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get current user'));
    }
  }

  @override
  Future<Either<Failure, String>> selectTenant(String tenantId) async {
    try {
      // Store selected tenant
      await sharedPreferences.setString(AppConstants.keyTenantId, tenantId);

      // TODO: Call backend API to get tenant-specific token

      return Right(tenantId);
    } catch (e) {
      return Left(CacheFailure('Failed to select tenant'));
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return await remoteDataSource.isAuthenticated();
  }

  /// Store user data locally
  Future<void> _storeUserData(String userId) async {
    await sharedPreferences.setString(AppConstants.keyUserId, userId);
  }

  /// Clear user data from local storage
  Future<void> _clearUserData() async {
    await Future.wait([
      sharedPreferences.remove(AppConstants.keyUserId),
      sharedPreferences.remove(AppConstants.keyTenantId),
      sharedPreferences.remove(AppConstants.keyAccessToken),
    ]);
  }
}
