import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  final GoogleSignIn _googleSignIn;
  final FirebaseAuth _firebaseAuth;

  AuthRemoteDataSource(this._dio, this._googleSignIn, this._firebaseAuth);

  /// Sign in with email and password using REST API
  /// TEMPORARY: Bypassing Firebase auth - accepting any credentials
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    // TEMPORARY BYPASS: Return mock user without API call
    return UserModel(
      id: 'mock-user-id',
      email: email,
      displayName: 'Test User',
      role: 'admin',
      tenants: [],
    );
    
    // ORIGINAL CODE - COMMENTED OUT FOR TEMPORARY BYPASS
    // try {
    //   final response = await _dio.post(
    //     ApiConstants.loginEndpoint,
    //     data: {'email': email, 'password': password},
    //   );

    //   if (response.statusCode == 200) {
    //     return UserModel.fromJson(response.data);
    //   } else {
    //     throw AuthException('Invalid email or password');
    //   }
    // } catch (e) {
    //   if (e is DioException) {
    //     throw AuthException(
    //       e.response?.data['message'] ?? 'Authentication failed',
    //     );
    //   }
    //   throw AuthException('An error occurred during sign in');
    // }
  }

  /// Sign in with Google (Assuming backend supports it via token exchange)
  Future<UserModel> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw AuthException('Google sign in cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);

      // Get ID Token from Firebase
      final String? idToken = await userCredential.user?.getIdToken();

      if (idToken == null) {
        throw AuthException('Failed to get ID token from Firebase');
      }

      // Send the token to your backend for exchange
      try {
        final response = await _dio.post(
          ApiConstants.googleAuthEndpoint,
          data: {'idToken': idToken},
        );

        if (response.statusCode == 200) {
          return UserModel.fromJson(response.data);
        }
      } on DioException catch (e) {
        // If backend is unavailable, fall back to Firebase user data
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.response?.statusCode == 404) {
          final firebaseUser = userCredential.user;
          if (firebaseUser != null) {
            return UserModel(
              id: firebaseUser.uid,
              email: firebaseUser.email ?? '',
              displayName: firebaseUser.displayName,
              role: 'billing', // Default role for Firebase-only auth
              tenants: [], // No tenants without backend
            );
          }
        }
        throw AuthException('Failed to exchange Google token with backend');
      }
      throw AuthException('Failed to exchange Google token with backend');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Google sign in failed: ${e.toString()}');
    }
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
