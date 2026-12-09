import 'package:moc_mobile/data/data_source/handoff/handoff_data_source.dart';
import 'package:moc_mobile/data/mappers/handoff_mapper.dart';
import 'package:moc_mobile/data/models/handoff_model.dart';
import 'package:moc_mobile/domain/entities/handoff_entity.dart';
import 'package:moc_mobile/domain/repositories/handoff_repository.dart';

class HandoffRepositoryImpl implements HandoffRepository {
  const HandoffRepositoryImpl({required this.handoffDataSource});

  final HandoffDataSource handoffDataSource;

  @override
  Future<HandoffEntity> getHandoff() async {
    final HandoffModel model = await handoffDataSource.getHandoff();
    return HandoffMapper.toEntity(model);
  }
}
