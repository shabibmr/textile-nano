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
        // Mock Interceptor for local verification
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            // Mock Login
            if (options.path.contains(ApiConstants.loginEndpoint)) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: {
                    'id': 'user_1',
                    'email': 'admin@algotailor.com',
                    'displayName': 'Admin User',
                    'role': 'admin',
                    'tenants': [
                      {
                        'id': 'tenant_1',
                        'name': 'Main Store',
                        'logo': null,
                        'isActive': true,
                        'role': 'owner',
                      },
                    ],
                    'token': 'mock_token_123',
                  },
                  statusCode: 200,
                ),
              );
            }

            // Mock Google Login
            if (options.path.contains('/auth/google')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: {
                    'id': 'user_google_1',
                    'email': 'google_user@algotailor.com',
                    'displayName': 'Google User',
                    'role': 'admin',
                    'tenants': [
                      {
                        'id': 'tenant_1',
                        'name': 'Main Store',
                        'logo': null,
                        'isActive': true,
                        'role': 'owner',
                      },
                    ],
                    'token': 'mock_google_token_123',
                  },
                  statusCode: 200,
                ),
              );
            }

            // Mock Get Current User
            if (options.path.contains('/auth/me')) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: {
                    'id': 'user_1',
                    'email': 'admin@algotailor.com',
                    'displayName': 'Admin User',
                    'role': 'admin',
                    'tenants': [
                      {
                        'id': 'tenant_1',
                        'name': 'Main Store',
                        'logo': null,
                        'isActive': true,
                        'role': 'owner',
                      },
                    ],
                  },
                  statusCode: 200,
                ),
              );
            }

            // Mock Get Contacts
            if (options.path.contains(ApiConstants.contactsEndpoint)) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: [
                    {
                      'id': 'c1',
                      'name': 'Supplier A',
                      'type': 'supplier',
                      'email': 'a@s.com',
                    },
                    {
                      'id': 'c2',
                      'name': 'Customer B',
                      'type': 'customer',
                      'email': 'b@c.com',
                    },
                  ],
                  statusCode: 200,
                ),
              );
            }

            // Mock Get Products
            if (options.path.contains(ApiConstants.productsEndpoint)) {
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: [
                    {
                      'item_id': 1,
                      'item_name': 'Cotton Fabric',
                      'std_cost': 10.0,
                      'default_price': 15.0,
                      'sku_code': 'CF01',
                    },
                    {
                      'item_id': 2,
                      'item_name': 'Silk Fabric',
                      'std_cost': 50.0,
                      'default_price': 80.0,
                      'sku_code': 'SF01',
                    },
                  ],
                  statusCode: 200,
                ),
              );
            }

            // Mock Transactions
            if (options.path.contains(ApiConstants.purchasesEndpoint) ||
                options.path.contains(ApiConstants.salesOrdersEndpoint)) {
              if (options.method == 'GET') {
                return handler.resolve(
                  Response(requestOptions: options, data: [], statusCode: 200),
                );
              }
              if (options.method == 'POST') {
                return handler.resolve(
                  Response(
                    requestOptions: options,
                    data: options.data,
                    statusCode: 200,
                  ),
                );
              }
            }

            // Add Tenant ID if available
            final tenantId = _tenantProvider.currentTenantId;
            if (tenantId != null) {
              options.headers['X-Tenant-ID'] = tenantId;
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
