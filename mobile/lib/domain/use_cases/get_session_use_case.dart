import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';

class GetSessionUseCase {
  const GetSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSessionEntity?> call() {
    return _repository.getSession();
  }
}
