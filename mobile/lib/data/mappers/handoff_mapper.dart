import 'package:moc_mobile/data/models/handoff_model.dart';
import 'package:moc_mobile/domain/entities/handoff_entity.dart';

class HandoffMapper {
  static HandoffEntity toEntity(HandoffModel model) {
    return HandoffEntity(
      handoffCode: model.handoffCode,
      expiresInSeconds: model.expiresInSeconds,
      handoffUrl: model.handoffUrl,
      webBase: model.webBase,
    );
  }
}
