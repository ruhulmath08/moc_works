import 'package:moc_mobile/domain/entities/handoff_entity.dart';

abstract class HandoffRepository {
  Future<HandoffEntity> getHandoff();
}
