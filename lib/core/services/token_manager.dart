import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';

/// Token manager for handling JWT tokens with automatic refresh
class TokenManager {
  static TokenManager? _instance;
  static TokenManager get instance => _instance ??= TokenManager._internal();
  
  TokenManager._internal();
  
  Timer? _refreshTimer;
  String? _currentToken;
  
  /// Get the current token
  Future<String?> getToken() async {
    if (_currentToken != null) return _currentToken;
    
    final prefs = await SharedPreferences.getInstance();
    _currentToken = prefs.getString(AppConstants.authTokenKey);
    return _currentToken;
  }
  
  /// Set and store the token
  Future<void> setToken(String token) async {
    _currentToken = token;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.authTokenKey, token);
    
    // 자동 새로고침 스케줄링 비활성화 (무한 루프 방지)
    // _scheduleTokenRefresh(token);
  }
  
  /// Clear the stored token
  Future<void> clearToken() async {
    _currentToken = null;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.authTokenKey);
  }
  
  /// Check if token is expired or about to expire
  bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      
      final payload = parts[1];
      // Add padding if needed
      final paddedPayload = payload + '=' * (4 - payload.length % 4);
      final decoded = base64.decode(paddedPayload);
      final payloadMap = json.decode(utf8.decode(decoded));
      
      final exp = payloadMap['exp'] as int?;
      if (exp == null) return true;
      
      final expDateTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();
      
      // Consider token expired if it expires within 5 minutes
      return expDateTime.isBefore(now.add(const Duration(minutes: 5)));
    } catch (e) {
      return true;
    }
  }
  
  /// Refresh the token using the backend API
  Future<String?> refreshToken() async {
    try {
      final currentToken = await getToken();
      if (currentToken == null) return null;
      
      final apiClient = ApiClient();
      final response = await apiClient.post(
        '/auth/refresh-token',
        options: Options(
          headers: {'Authorization': 'Bearer $currentToken'},
        ),
      );
      
      final newToken = response.data['token'] as String?;
      if (newToken != null) {
        // 새 토큰 저장 시 자동 refresh 스케줄링 방지 (무한 루프 방지)
        _currentToken = newToken;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.authTokenKey, newToken);
        
        // 자동 스케줄링 완전 비활성화
        // _scheduleTokenRefresh(newToken);
        return newToken;
      }
      return null;
    } catch (e) {
      // If refresh fails, clear the token to force re-login
      await clearToken();
      return null;
    }
  }
  
  /// Schedule automatic token refresh
  void _scheduleTokenRefresh(String token) {
    _refreshTimer?.cancel();
    
    try {
      final parts = token.split('.');
      if (parts.length != 3) return;
      
      final payload = parts[1];
      final paddedPayload = payload + '=' * (4 - payload.length % 4);
      final decoded = base64.decode(paddedPayload);
      final payloadMap = json.decode(utf8.decode(decoded));
      
      final exp = payloadMap['exp'] as int?;
      if (exp == null) return;
      
      final expDateTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();
      
      // Schedule refresh 10 minutes before expiration
      final refreshTime = expDateTime.subtract(const Duration(minutes: 10));
      
      if (refreshTime.isAfter(now)) {
        final duration = refreshTime.difference(now);
        _refreshTimer = Timer(duration, () async {
          await refreshToken();
        });
      }
    } catch (e) {
      // Failed to schedule token refresh - not critical
    }
  }
  
  /// Validate and potentially refresh token
  Future<String?> getValidToken() async {
    final token = await getToken();
    if (token == null) return null;
    
    // 자동 토큰 새로고침 비활성화 (무한 루프 방지)
    // if (isTokenExpired(token)) {
    //   return await refreshToken();
    // }
    
    return token;
  }
  
  /// Initialize token manager (call this on app start)
  Future<void> initialize() async {
    final token = await getToken();
    if (token != null) {
      // 임시로 자동 새로고침 비활성화 (무한 루프 방지)
      // if (isTokenExpired(token)) {
      //   await refreshToken();
      // } else {
      //   _scheduleTokenRefresh(token);
      // }
      print('TokenManager initialized with existing token');
    }
  }
}