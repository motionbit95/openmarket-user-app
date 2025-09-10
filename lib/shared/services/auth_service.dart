import '../models/user_model.dart';
import '../services/api_service.dart';
import '../../core/constants/api_constants.dart';

class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  /// 사용자 로그인
  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _apiService.post(
      '/users/login',
      data: request.toJson(),
    );
    
    return LoginResponse.fromJson(response.data);
  }

  /// 사용자 회원가입
  Future<User> signup(SignupRequest request) async {
    final response = await _apiService.post(
      '/users',
      data: request.toJson(),
    );
    
    return User.fromJson(response.data);
  }

  /// 이메일 인증 코드 발송
  Future<String> sendEmailVerification(String email) async {
    final response = await _apiService.post(
      '/auth/send-verification',
      data: {'email': email},
    );
    
    return response.data['message'];
  }

  /// 이메일 인증 코드 확인
  Future<bool> verifyEmailCode(String email, String code) async {
    final response = await _apiService.post(
      '/auth/verify-code',
      data: {
        'email': email,
        'code': code,
      },
    );
    
    return response.data['success'] ?? false;
  }

  /// 비밀번호 찾기 (이메일 인증 코드 발송)
  Future<String> sendPasswordResetCode(String email) async {
    // 비밀번호 찾기도 같은 이메일 인증 API 사용
    return sendEmailVerification(email);
  }

  /// 비밀번호 재설정 (코드 확인 후)
  Future<bool> resetPassword(String email, String code, String newPassword) async {
    try {
      final response = await _apiService.post(
        ApiConstants.resetPassword,
        data: {
          'email': email,
          'verification_code': code,
          'new_password': newPassword,
        },
      );
      
      return response.data['success'] ?? false;
    } catch (e) {
      if (e.toString().contains('400')) {
        throw Exception('인증 코드가 올바르지 않거나 만료되었습니다.');
      } else if (e.toString().contains('404')) {
        throw Exception('등록되지 않은 이메일입니다.');
      } else if (e.toString().contains('422')) {
        throw Exception('비밀번호 형식이 올바르지 않습니다.');
      }
      throw Exception('비밀번호 재설정 중 오류가 발생했습니다: ${e.toString()}');
    }
  }

  /// 사용자 정보 조회
  Future<User> getUserById(String userId) async {
    final response = await _apiService.get('/users/$userId');
    return User.fromJson(response.data);
  }

  /// 사용자 정보 수정
  Future<User> updateUser(String userId, Map<String, dynamic> data) async {
    final response = await _apiService.put('/users/$userId', data: data);
    return User.fromJson(response.data);
  }

  /// 비밀번호 변경
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _apiService.put(
        ApiConstants.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
      
      return response.data['success'] ?? false;
    } catch (e) {
      if (e.toString().contains('400')) {
        throw Exception('현재 비밀번호가 올바르지 않습니다.');
      } else if (e.toString().contains('422')) {
        throw Exception('새 비밀번호 형식이 올바르지 않습니다.');
      } else if (e.toString().contains('401')) {
        throw Exception('로그인이 필요합니다.');
      }
      throw Exception('비밀번호 변경 중 오류가 발생했습니다: ${e.toString()}');
    }
  }
}