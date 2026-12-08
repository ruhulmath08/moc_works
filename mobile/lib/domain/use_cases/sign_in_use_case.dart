import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';

class SignInUseCase {
  const SignInUseCase({required this.authRepository});

  final AuthRepository authRepository;

  Future<AuthSessionEntity> call({
    required String email,
    required String password,
  }) async {
    return await authRepository.login(email: email, password: password);
  }
}
