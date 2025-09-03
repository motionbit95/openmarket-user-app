import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/api_constants.dart';
import '../models/user_model.dart';
import '../models/auth_response.dart';

class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();
  AuthService._();

  String? _accessToken;
  String? _refreshToken;
  User? _currentUser;

  // Getters
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _accessToken != null && _currentUser != null;

  // Initialize auth service (load saved tokens)
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString(_accessTokenKey);
    _refreshToken = prefs.getString(_refreshTokenKey);
    
    final userDataString = prefs.getString(_userDataKey);
    if (userDataString != null) {
      try {
        final userData = json.decode(userDataString);
        _currentUser = User.fromJson(userData);
      } catch (e) {
        // If user data is corrupted, clear it
        await _clearTokens();
      }
    }
  }

  // Login
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}'),
        headers: ApiConstants.defaultHeaders,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(json.decode(response.body));
        await _saveAuthData(authResponse);
        return authResponse;
      } else if (response.statusCode == 401) {
        throw AuthException('이메일 또는 비밀번호가 올바르지 않습니다.');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw AuthException(errorData['message'] ?? '로그인에 실패했습니다.');
      } else {
        throw AuthException('로그인 중 오류가 발생했습니다. (${response.statusCode})');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Register
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}'),
        headers: ApiConstants.defaultHeaders,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(json.decode(response.body));
        await _saveAuthData(authResponse);
        return authResponse;
      } else if (response.statusCode == 409) {
        throw AuthException('이미 존재하는 이메일입니다.');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw AuthException(errorData['message'] ?? '회원가입에 실패했습니다.');
      } else {
        throw AuthException('회원가입 중 오류가 발생했습니다. (${response.statusCode})');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      if (_accessToken != null) {
        await http.post(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.logout}'),
          headers: {
            ...ApiConstants.defaultHeaders,
            'Authorization': 'Bearer $_accessToken',
          },
        );
      }
    } catch (e) {
      // Continue with logout even if server request fails
    } finally {
      await _clearTokens();
    }
  }

  // Get current user profile
  Future<User> getProfile() async {
    if (!isLoggedIn) throw AuthException('로그인이 필요합니다.');

    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.profile}'),
        headers: {
          ...ApiConstants.defaultHeaders,
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        _currentUser = User.fromJson(userData);
        await _saveUserData(_currentUser!);
        return _currentUser!;
      } else if (response.statusCode == 401) {
        await _handleTokenExpiry();
        throw AuthException('인증이 만료되었습니다. 다시 로그인해주세요.');
      } else {
        throw AuthException('프로필을 불러오는데 실패했습니다.');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Update profile
  Future<User> updateProfile(UpdateProfileRequest request) async {
    if (!isLoggedIn) throw AuthException('로그인이 필요합니다.');

    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.updateProfile}'),
        headers: {
          ...ApiConstants.defaultHeaders,
          'Authorization': 'Bearer $_accessToken',
        },
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        _currentUser = User.fromJson(userData);
        await _saveUserData(_currentUser!);
        return _currentUser!;
      } else if (response.statusCode == 401) {
        await _handleTokenExpiry();
        throw AuthException('인증이 만료되었습니다. 다시 로그인해주세요.');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw AuthException(errorData['message'] ?? '프로필 수정에 실패했습니다.');
      } else {
        throw AuthException('프로필 수정에 실패했습니다.');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Change password
  Future<void> changePassword(ChangePasswordRequest request) async {
    if (!isLoggedIn) throw AuthException('로그인이 필요합니다.');

    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.changePassword}'),
        headers: {
          ...ApiConstants.defaultHeaders,
          'Authorization': 'Bearer $_accessToken',
        },
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        // Password changed successfully
        return;
      } else if (response.statusCode == 401) {
        await _handleTokenExpiry();
        throw AuthException('인증이 만료되었습니다. 다시 로그인해주세요.');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        throw AuthException(errorData['message'] ?? '비밀번호 변경에 실패했습니다.');
      } else {
        throw AuthException('비밀번호 변경에 실패했습니다.');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Refresh token
  Future<void> refreshToken() async {
    if (_refreshToken == null) {
      throw AuthException('리프레시 토큰이 없습니다.');
    }

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.refresh}'),
        headers: ApiConstants.defaultHeaders,
        body: json.encode({
          'refreshToken': _refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(json.decode(response.body));
        await _saveAuthData(authResponse);
      } else {
        await _handleTokenExpiry();
        throw AuthException('토큰 갱신에 실패했습니다.');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('토큰 갱신 중 오류가 발생했습니다: $e');
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    if (!isLoggedIn) throw AuthException('로그인이 필요합니다.');

    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.deleteAccount}'),
        headers: {
          ...ApiConstants.defaultHeaders,
          'Authorization': 'Bearer $_accessToken',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _clearTokens();
      } else if (response.statusCode == 401) {
        await _handleTokenExpiry();
        throw AuthException('인증이 만료되었습니다.');
      } else {
        throw AuthException('계정 삭제에 실패했습니다.');
      }
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('네트워크 오류가 발생했습니다: $e');
    }
  }

  // Private methods
  Future<void> _saveAuthData(AuthResponse authResponse) async {
    _accessToken = authResponse.accessToken;
    _refreshToken = authResponse.refreshToken;
    _currentUser = authResponse.user;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, _accessToken!);
    await prefs.setString(_refreshTokenKey, _refreshToken!);
    await prefs.setString(_userDataKey, json.encode(_currentUser!.toJson()));
  }

  Future<void> _saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, json.encode(user.toJson()));
  }

  Future<void> _clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userDataKey);
  }

  Future<void> _handleTokenExpiry() async {
    await _clearTokens();
    // Here you could also trigger a navigation to login page
    // or emit an event that the UI can listen to
  }

  // Helper method to get authorization header
  Map<String, String> getAuthHeaders() {
    if (_accessToken == null) {
      throw AuthException('로그인이 필요합니다.');
    }
    
    return {
      ...ApiConstants.defaultHeaders,
      'Authorization': 'Bearer $_accessToken',
    };
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}