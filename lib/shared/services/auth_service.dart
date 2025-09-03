import '../models/user_model.dart';
import '../services/api_service.dart';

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
    // 먼저 코드 확인
    final isCodeValid = await verifyEmailCode(email, code);
    if (!isCodeValid) {
      throw Exception('인증 코드가 올바르지 않습니다.');
    }

    // TODO: 비밀번호 재설정 API가 있다면 여기에 구현
    // 현재는 코드 확인만 수행
    return true;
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
}