class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.tokenType,
    required this.sessionDurationMinutes,
    required this.userId,
    required this.email,
    required this.fullName,
  });

  final String accessToken;
  final String tokenType;
  final int sessionDurationMinutes;
  final String userId;
  final String email;
  final String fullName;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      accessToken: json['access_token'] as String,
      tokenType: (json['token_type'] as String?) ?? 'bearer',
      sessionDurationMinutes: json['session_duration_minutes'] as int,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      fullName: json['fullname'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'session_duration_minutes': sessionDurationMinutes,
      'user_id': userId,
      'email': email,
      'fullname': fullName,
    };
  }
}
