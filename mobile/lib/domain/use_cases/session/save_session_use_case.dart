import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';

class SaveSessionUseCase {
  const SaveSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required AuthSessionEntity session}) {
    return _repository.saveSession(session: session);
  }
}
