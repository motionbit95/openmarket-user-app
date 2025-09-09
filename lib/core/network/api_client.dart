import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/api_constants.dart';
import '../services/token_manager.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add logger in debug mode
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    // Add auth interceptor
    _dio.interceptors.add(AuthInterceptor());
  }

  Dio get dio => _dio;

  // GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  // POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  // PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException('연결 시간이 초과되었습니다.');
        case DioExceptionType.badResponse:
          return ApiException(
            error.response?.data['message'] ?? '서버 오류가 발생했습니다.',
            statusCode: error.response?.statusCode,
          );
        case DioExceptionType.cancel:
          return ApiException('요청이 취소되었습니다.');
        case DioExceptionType.unknown:
          return ApiException('네트워크 오류가 발생했습니다.');
        default:
          return ApiException('알 수 없는 오류가 발생했습니다.');
      }
    }
    return ApiException('예상치 못한 오류가 발생했습니다.');
  }
}

class AuthInterceptor extends Interceptor {
  // Test endpoints that don't require authentication
  final List<String> _testEndpoints = [
    '/orders',
    '/orders/direct',
    '/payment/inicis/request',
    '/payment/inicis/callback',
    '/coupons/user/',
    '/address/user/',
  ];

  bool _isTestEndpoint(String path) {
    return _testEndpoints.any((endpoint) => path.startsWith(endpoint));
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // For testing: Skip auth for certain endpoints and add test user ID
    if (_isTestEndpoint(options.path)) {
      // Add test user ID to request data if not present
      if (options.data is Map<String, dynamic>) {
        final data = options.data as Map<String, dynamic>;
        if (!data.containsKey('userId')) {
          data['userId'] = '1'; // Test user ID
        }
      }
      // Skip authentication for test endpoints
      return super.onRequest(options, handler);
    }

    // Add auth token if available for other endpoints
    final token = await TokenManager.instance.getValidToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Try to refresh the token
      final newToken = await TokenManager.instance.refreshToken();
      
      if (newToken != null) {
        // Retry the original request with the new token
        final originalRequest = err.requestOptions;
        originalRequest.headers['Authorization'] = 'Bearer $newToken';
        
        try {
          final dio = Dio(); // Create a new Dio instance to avoid interceptor loop
          final response = await dio.request(
            originalRequest.path,
            options: Options(
              method: originalRequest.method,
              headers: originalRequest.headers,
            ),
            data: originalRequest.data,
            queryParameters: originalRequest.queryParameters,
          );
          handler.resolve(response);
          return;
        } catch (e) {
          // If retry fails, continue with the original error
        }
      } else {
        // Token refresh failed, clear token and logout
        await TokenManager.instance.clearToken();
      }
    }
    super.onError(err, handler);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}