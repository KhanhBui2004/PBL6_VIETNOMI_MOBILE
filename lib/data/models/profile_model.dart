import 'dart:ffi';

class Profile {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String passwordHash;
  final String avtUrl;
  final String role;
  final Bool delFlag;
  final String otp;
  final String otpExpiryTime;
  final String refreshToken;
  final DateTime createAt;
  final DateTime updateAt;
  final DateTime? deleteAt;

  Profile({
    required this.avtUrl,
    required this.otp,
    required this.role,
    required this.passwordHash,
    required this.otpExpiryTime,
    required this.refreshToken,
    required this.id,
    required this.username,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    required this.createAt,
    required this.updateAt,
    required this.delFlag,
    this.deleteAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] ?? 0,
    firstName: json['first_name'] ?? '',
    lastName: json['last_name'] ?? '',
    username: json['username'] ?? '',
    email: json['email'] ?? '',
    passwordHash: json['password_hash'] ?? '',
    avtUrl: json['avatar_url'] ?? '',
    role: json['role'] ?? '',
    delFlag: json['delFlag'] ?? 0,
    otp: json['otp'] ?? 0,
    otpExpiryTime: json['otp_expiry_time'] ?? 0,
    refreshToken: json['refreshToken'] ?? 0,
    createAt: DateTime.tryParse(json['createAt'] ?? '') ?? DateTime.now(),
    updateAt: DateTime.tryParse(json['updateAt'] ?? '') ?? DateTime.now(),
    deleteAt: json['deleteAt'] != null
        ? DateTime.tryParse(json['deleteAt'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'username': username,
    'email': email,
    'passwordHash': passwordHash,
    'avtUrl': avtUrl,
    'role': role,
    'delFlag': delFlag,
    'otp': otp,
    'otpExpiryTime': otpExpiryTime,
    'refreshToken': refreshToken,
    'createAt': createAt.toIso8601String(),
    'updateAt': updateAt.toIso8601String(),
    'deleteAt': deleteAt?.toIso8601String(),
  };
}
