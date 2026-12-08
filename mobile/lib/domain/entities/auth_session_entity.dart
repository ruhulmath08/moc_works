import 'package:moc_mobile/domain/entities/app_user_entity.dart';

class AuthSessionEntity {
  const AuthSessionEntity({
    required this.accessToken,
    required this.tokenType,
    required this.sessionDurationMinutes,
    required this.user,
  });

  final String accessToken;
  final String tokenType;
  final int sessionDurationMinutes;
  final AppUserEntity user;
}
