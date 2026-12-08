import 'package:moc_mobile/data/models/auth_session_model.dart';
import 'package:moc_mobile/domain/entities/app_user_entity.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';

class AuthSessionMapper {
  static AuthSessionEntity toEntity(AuthSessionModel model) {
    return AuthSessionEntity(
      accessToken: model.accessToken,
      tokenType: model.tokenType,
      sessionDurationMinutes: model.sessionDurationMinutes,
      user: AppUserEntity(
        id: model.userId,
        email: model.email,
        fullName: model.fullName,
      ),
    );
  }

  static AuthSessionModel toModel(AuthSessionEntity entity) {
    return AuthSessionModel(
      accessToken: entity.accessToken,
      tokenType: entity.tokenType,
      sessionDurationMinutes: entity.sessionDurationMinutes,
      userId: entity.user.id,
      email: entity.user.email,
      fullName: entity.user.fullName,
    );
  }
}
