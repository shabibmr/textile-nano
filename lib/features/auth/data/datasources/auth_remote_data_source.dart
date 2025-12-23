import 'package:dio/dio.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import '../../../../core/constants/constants.dart';
// import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  // final GoogleSignIn _googleSignIn;
  // final FirebaseAuth _firebaseAuth;

  AuthRemoteDataSource(this._dio, /* this._googleSignIn, this._firebaseAuth */);

  /// Sign in with email and password using REST API
  /// TEMPORARY: Bypassing Firebase auth for rapid development
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    // Artificial delay to simulate network
    await Future.delayed(const Duration(milliseconds: 500));

    // Return a mock user for any credentials during the bypass
    return UserModel(
      id: 'user_1',
      email: email,
      displayName: 'Test User',
      role: 'admin',
      tenants: [
        TenantModel(
          id: 'tenant_1',
          name: 'Mock Organization',
        ),
      ],
    );
  }

  /// Sign in with Google
  /// TEMPORARY: Bypassing Google auth for rapid development
  Future<UserModel> signInWithGoogle() async {
    // Artificial delay to simulate network
    await Future.delayed(const Duration(milliseconds: 500));

    return UserModel(
      id: 'user_1',
      email: 'google-test@example.com',
      displayName: 'Google Test User',
      role: 'admin',
      tenants: [
        TenantModel(
          id: 'tenant_1',
          name: 'Mock Organization',
        ),
      ],
    );
  }

  /// Sign in with Apple
  /// TEMPORARY: Bypassing Apple auth for rapid development
  Future<UserModel> signInWithApple() async {
    // Artificial delay to simulate network
    await Future.delayed(const Duration(milliseconds: 500));

    return UserModel(
      id: 'user_1',
      email: 'apple-test@example.com',
      displayName: 'Apple Test User',
      role: 'admin',
      tenants: [
        TenantModel(
          id: 'tenant_1',
          name: 'Mock Organization',
        ),
      ],
    );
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
