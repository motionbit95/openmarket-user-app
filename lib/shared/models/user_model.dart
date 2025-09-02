import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User extends Equatable {
  final String id;
  final String user_name;
  final String email;
  final String? phone;
  final int? mileage;
  final DateTime created_at;
  final DateTime updated_at;

  const User({
    required this.id,
    required this.user_name,
    required this.email,
    this.phone,
    this.mileage,
    required this.created_at,
    required this.updated_at,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  @override
  List<Object?> get props => [
        id,
        user_name,
        email,
        phone,
        mileage,
        created_at,
        updated_at,
      ];

  User copyWith({
    String? id,
    String? user_name,
    String? email,
    String? phone,
    int? mileage,
    DateTime? created_at,
    DateTime? updated_at,
  }) {
    return User(
      id: id ?? this.id,
      user_name: user_name ?? this.user_name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      mileage: mileage ?? this.mileage,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? this.updated_at,
    );
  }
}

@JsonSerializable()
class LoginRequest extends Equatable {
  final String email;
  final String password;

  const LoginRequest({
    required this.email,
    required this.password,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);

  @override
  List<Object> get props => [email, password];
}

@JsonSerializable()
class LoginResponse extends Equatable {
  final String message;
  final User user;
  final String token;

  const LoginResponse({
    required this.message,
    required this.user,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);

  @override
  List<Object> get props => [message, user, token];
}

@JsonSerializable()
class SignupRequest extends Equatable {
  final String user_name;
  final String email;
  final String password;
  final String? phone;

  const SignupRequest({
    required this.user_name,
    required this.email,
    required this.password,
    this.phone,
  });

  factory SignupRequest.fromJson(Map<String, dynamic> json) =>
      _$SignupRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SignupRequestToJson(this);

  @override
  List<Object?> get props => [user_name, email, password, phone];
}

@JsonSerializable()
class EmailVerificationRequest extends Equatable {
  final String email;

  const EmailVerificationRequest({
    required this.email,
  });

  factory EmailVerificationRequest.fromJson(Map<String, dynamic> json) =>
      _$EmailVerificationRequestFromJson(json);
  Map<String, dynamic> toJson() => _$EmailVerificationRequestToJson(this);

  @override
  List<Object> get props => [email];
}

@JsonSerializable()
class VerifyCodeRequest extends Equatable {
  final String email;
  final String code;

  const VerifyCodeRequest({
    required this.email,
    required this.code,
  });

  factory VerifyCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$VerifyCodeRequestFromJson(json);
  Map<String, dynamic> toJson() => _$VerifyCodeRequestToJson(this);

  @override
  List<Object> get props => [email, code];
}