import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  String? lastToken;

  AuthRemoteDataSource(this._dio);

  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return _session(response.data);
    } on DioException catch (error) {
      throw AuthException(_message(error));
    }
  }

  Future<UserModel> signInWithGoogle() async {
    throw AuthException('Google sign-in is not available for this database.');
  }

  Future<UserModel> signInWithApple() async {
    throw AuthException('Apple sign-in is not available for this database.');
  }

  Future<void> signOut() async {
    lastToken = null;
    _dio.options.headers.remove('Authorization');
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      if (response.statusCode == 200 && response.data is Map) {
        return UserModel.fromJson(Map<String, dynamic>.from(response.data));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    return (await getCurrentUser()) != null;
  }

  UserModel _session(dynamic data) {
    final body = Map<String, dynamic>.from(data as Map);
    final token = body['token'] as String?;
    if (token == null || token.isEmpty) {
      throw AuthException('Login did not return a token.');
    }
    lastToken = token;
    _dio.options.headers['Authorization'] = 'Bearer $token';
    return UserModel.fromJson(Map<String, dynamic>.from(body['user'] as Map));
  }

  String _message(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] != null) return data['error'].toString();
    return 'Login failed';
  }
}
