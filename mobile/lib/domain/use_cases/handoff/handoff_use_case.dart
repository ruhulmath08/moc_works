import 'package:moc_mobile/domain/entities/handoff_entity.dart';
import 'package:moc_mobile/domain/repositories/handoff_repository.dart';

class HandoffUseCase {
  final HandoffRepository handoffRepository;

  HandoffUseCase({required this.handoffRepository});

  Future<HandoffEntity> call() async {
    return await handoffRepository.getHandoff();
  }
}