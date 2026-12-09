import 'package:moc_mobile/data/models/handoff_model.dart';

abstract class HandoffDataSource {
  Future<HandoffModel> getHandoff();
}
