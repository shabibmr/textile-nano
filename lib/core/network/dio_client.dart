import 'package:dio/dio.dart';
import '../constants/constants.dart';
import '../services/tenant_provider.dart';

class DioClient {
  final Dio _dio;
  final TenantProvider _tenantProvider;

  DioClient(this._dio, this._tenantProvider) {
    _dio
      ..options.baseUrl = ApiConstants.baseUrl
      ..options.connectTimeout = const Duration(seconds: 30)
      ..options.receiveTimeout = const Duration(seconds: 30)
      ..options.headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      }
      ..interceptors.addAll([
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final tenantId = _tenantProvider.currentTenantId;
            if (tenantId != null) {
              options.headers['X-Company-Id'] = tenantId;
            }
            return handler.next(options);
          },
        ),
        // Logging Interceptor
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
        ),
      ]);
  }

  Dio get dio => _dio;

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
