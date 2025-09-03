import 'user_model.dart';

class AuthResponse {
  final User user;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  AuthResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user'] ?? {}),
      accessToken: json['accessToken'] ?? json['access_token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'] ?? '',
      expiresAt: json['expiresAt'] != null 
          ? DateTime.parse(json['expiresAt'])
          : DateTime.now().add(const Duration(hours: 24)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  bool get isTokenExpired => DateTime.now().isAfter(expiresAt);
  
  bool get isTokenExpiringSoon {
    final now = DateTime.now();
    final fiveMinutesFromNow = now.add(const Duration(minutes: 5));
    return fiveMinutesFromNow.isAfter(expiresAt);
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class RegisterRequest {
  final String email;
  final String userName;
  final String password;
  final String? phone;

  RegisterRequest({
    required this.email,
    required this.userName,
    required this.password,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'userName': userName,
      'password': password,
      if (phone != null) 'phone': phone,
    };
  }
}

class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;

  ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    };
  }
}

class UpdateProfileRequest {
  final String? userName;
  final String? phone;
  final String? profileImageUrl;

  UpdateProfileRequest({
    this.userName,
    this.phone,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (userName != null) data['userName'] = userName;
    if (phone != null) data['phone'] = phone;
    if (profileImageUrl != null) data['profileImageUrl'] = profileImageUrl;
    return data;
  }

  bool get hasChanges => userName != null || phone != null || profileImageUrl != null;
}