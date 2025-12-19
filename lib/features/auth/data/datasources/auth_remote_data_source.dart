import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

@singleton
class AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSource(this._dio);

  /// Sign in with email and password using REST API
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw AuthException('Invalid email or password');
      }
    } catch (e) {
      if (e is DioException) {
        throw AuthException(
          e.response?.data['message'] ?? 'Authentication failed',
        );
      }
      throw AuthException('An error occurred during sign in');
    }
  }

  /// Sign in with Google (Assuming backend supports it via token exchange)
  Future<UserModel> signInWithGoogle() async {
    // This would typically involve getting a token from Google
    // and sending it to your backend.
    throw UnimplementedError('Google sign in for REST API not implemented yet');
  }

  /// Sign out
  Future<void> signOut() async {
    // Usually a REST call to logout or just clearing local storage
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      // Ignore logout errors as we'll clear local state anyway
    }
  }

  /// Get current user data from REST API
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if user is authenticated (can be checked via local token existence)
  Future<bool> isAuthenticated() async {
    // This is usually handled by checking if we have a valid token in shared prefs
    // but the repo logic often uses this to check with backend.
    return (await getCurrentUser()) != null;
  }
}
