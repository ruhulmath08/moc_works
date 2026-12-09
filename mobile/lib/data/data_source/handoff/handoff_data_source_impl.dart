import 'package:dio/dio.dart';
import 'package:moc_mobile/core/constants/api_constants.dart';
import 'package:moc_mobile/core/network/api_call.dart';
import 'package:moc_mobile/data/data_source/handoff/handoff_data_source.dart';
import 'package:moc_mobile/data/models/handoff_model.dart';

class HandoffDataSourceImpl implements HandoffDataSource {
  HandoffDataSourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<HandoffModel> getHandoff() {
    return apiCall(() async {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.handoffPath,
      );

      final data = response.data;
      if (data == null) {
        throw StateError('Empty handoff response');
      }

      return HandoffModel.fromJson(data);
    });
  }
}
