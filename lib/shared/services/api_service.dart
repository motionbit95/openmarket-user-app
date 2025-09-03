import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';

class ApiService {
  late final Dio _dio;

  ApiService(String? token) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));

    // 요청/응답 인터셉터 추가 (로깅용)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Log request (in debug mode only)
          handler.next(options);
        },
        onResponse: (response, handler) {
          // Log response (in debug mode only)
          handler.next(response);
        },
        onError: (error, handler) {
          // Log error (in debug mode only)
          handler.next(error);
        },
      ),
    );
  }

  // 토큰 업데이트
  void updateToken(String? token) {
    _dio.options.headers['Authorization'] = token != null ? 'Bearer $token' : null;
  }

  // GET 요청
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // POST 요청
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // PUT 요청
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE 요청
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 에러 처리
  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('연결 시간이 초과되었습니다. 네트워크를 확인해주세요.');
        
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? '서버 오류가 발생했습니다.';
        
        switch (statusCode) {
          case 400:
            return Exception('잘못된 요청입니다: $message');
          case 401:
            return Exception('인증이 필요합니다. 다시 로그인해주세요.');
          case 403:
            return Exception('접근 권한이 없습니다.');
          case 404:
            return Exception('요청한 데이터를 찾을 수 없습니다.');
          case 500:
            return Exception('서버 내부 오류가 발생했습니다.');
          default:
            return Exception('서버 오류 ($statusCode): $message');
        }
        
      case DioExceptionType.cancel:
        return Exception('요청이 취소되었습니다.');
        
      case DioExceptionType.connectionError:
        return Exception('네트워크 연결을 확인해주세요.');
        
      default:
        return Exception('알 수 없는 오류가 발생했습니다.');
    }
  }
}

// ApiService Provider
final apiServiceProvider = Provider<ApiService>((ref) {
  // 토큰 가져오기 (추후 인증 구현 시 사용)
  // final token = ref.watch(authTokenProvider);
  const token = null; // 임시로 null 설정
  
  return ApiService(token);
});