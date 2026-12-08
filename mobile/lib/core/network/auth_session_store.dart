import 'package:moc_mobile/domain/entities/auth_session_entity.dart';

/// Session access used by [SessionInterceptor] and auth repository.
abstract class AuthSessionStore {
  Future<AuthSessionCredentials?> readCredentials();

  Future<AuthSessionEntity?> readSession();

  Future<void> saveSession(AuthSessionEntity session);

  Future<void> clearSession();
}

class AuthSessionCredentials {
  const AuthSessionCredentials({
    required this.accessToken,
    required this.tokenType,
  });

  final String accessToken;
  final String tokenType;
}
