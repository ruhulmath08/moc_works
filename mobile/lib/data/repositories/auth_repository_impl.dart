import 'package:moc_mobile/core/network/auth_session_store.dart';
import 'package:moc_mobile/data/data_source/auth/auth_remote_data_source.dart';
import 'package:moc_mobile/data/mappers/auth_session_mapper.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sessionStore,
  });

  final AuthRemoteDataSource remoteDataSource;
  final AuthSessionStore sessionStore;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    final model = await remoteDataSource.login(
      email: email,
      password: password,
    );
    return AuthSessionMapper.toEntity(model);
  }

  @override
  Future<void> saveSession({required AuthSessionEntity session}) {
    return sessionStore.saveSession(session);
  }

  @override
  Future<AuthSessionEntity?> getSession() {
    return sessionStore.readSession();
  }

  @override
  Future<void> clearSession() {
    return sessionStore.clearSession();
  }

  @override
  Future<void> logout() {
    return clearSession();
  }
}
