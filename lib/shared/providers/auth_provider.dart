import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/token_manager.dart';

// Auth Service Provider  
final authServiceProvider = Provider<AuthService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AuthService(apiService);
});

// Auth State
class AuthState {
  final User? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  bool get isLoggedIn => user != null && token != null;

  AuthState copyWith({
    User? user,
    String? token,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  AuthState clearError() {
    return copyWith(error: null);
  }

  AuthState logout() {
    return const AuthState();
  }
}

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final Ref _ref;

  AuthNotifier(this._authService, this._ref) : super(const AuthState()) {
    _initializeTokenManager();
    _loadStoredAuth();
  }
  
  // Initialize token manager
  Future<void> _initializeTokenManager() async {
    await TokenManager.instance.initialize();
  }

  // 저장된 로그인 정보 불러오기
  Future<void> _loadStoredAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.authTokenKey);
      final userId = prefs.getString(AppConstants.userIdKey);

      if (token != null && userId != null) {
        state = state.copyWith(isLoading: true);
        
        // 사용자 정보 조회
        final user = await _authService.getUserById(userId);
        
        // API Service 토큰 업데이트
        _ref.read(apiServiceProvider).updateToken(token);
        
        state = state.copyWith(
          user: user,
          token: token,
          isLoading: false,
        );
      }
    } catch (e) {
      // 저장된 정보가 유효하지 않은 경우 정리
      await _clearStoredAuth();
      state = state.copyWith(isLoading: false);
    }
  }

  // 로그인
  Future<bool> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final request = LoginRequest(email: email, password: password);
      final response = await _authService.login(request);
      
      // 로그인 정보 저장
      await _storeAuth(response.user, response.token);
      
      // TokenManager에 토큰 설정
      await TokenManager.instance.setToken(response.token);
      
      // API Service 토큰 업데이트
      _ref.read(apiServiceProvider).updateToken(response.token);
      
      state = state.copyWith(
        user: response.user,
        token: response.token,
        isLoading: false,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // 회원가입
  Future<bool> signup(SignupRequest request) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      await _authService.signup(request);
      
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // 로그아웃
  Future<void> logout() async {
    await _clearStoredAuth();
    await TokenManager.instance.clearToken();
    state = state.logout();
  }

  // 이메일 인증 코드 발송
  Future<bool> sendEmailVerification(String email) async {
    try {
      await _authService.sendEmailVerification(email);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // 이메일 인증 코드 확인
  Future<bool> verifyEmailCode(String email, String code) async {
    try {
      final isValid = await _authService.verifyEmailCode(email, code);
      return isValid;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // 비밀번호 재설정 코드 발송
  Future<bool> sendPasswordResetCode(String email) async {
    try {
      await _authService.sendPasswordResetCode(email);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // 비밀번호 재설정
  Future<bool> resetPassword(String email, String code, String newPassword) async {
    try {
      final success = await _authService.resetPassword(email, code, newPassword);
      return success;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // 사용자 정보 업데이트
  Future<bool> updateUser(Map<String, dynamic> data) async {
    if (state.user == null) return false;
    
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final updatedUser = await _authService.updateUser(state.user!.id, data);
      
      // 업데이트된 사용자 정보 저장
      if (state.token != null) {
        await _storeAuth(updatedUser, state.token!);
      }
      
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // 에러 클리어
  void clearError() {
    state = state.clearError();
  }

  // 로그인 정보 저장
  Future<void> _storeAuth(User user, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.authTokenKey, token);
    await prefs.setString(AppConstants.userIdKey, user.id);
  }

  // 저장된 로그인 정보 삭제
  Future<void> _clearStoredAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.authTokenKey);
    await prefs.remove(AppConstants.userIdKey);
  }
}

// Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService, ref);
});

// Convenience providers
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoggedIn;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final authTokenProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).token;
});

final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoading;
});

final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).error;
});