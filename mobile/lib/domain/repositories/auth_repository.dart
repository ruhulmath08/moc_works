import 'package:moc_mobile/domain/entities/auth_session_entity.dart';

abstract class AuthRepository {
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<void> saveSession({required AuthSessionEntity session});

  Future<AuthSessionEntity?> getSession();

  Future<void> clearSession();

  Future<void> logout();
}
