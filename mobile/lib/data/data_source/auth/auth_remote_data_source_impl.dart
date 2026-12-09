import 'package:dio/dio.dart';
import 'package:moc_mobile/core/constants/api_constants.dart';
import 'package:moc_mobile/core/network/api_call.dart';
import 'package:moc_mobile/core/network/session_interceptor.dart';
import 'package:moc_mobile/data/data_source/auth/auth_remote_data_source.dart';
import 'package:moc_mobile/data/models/auth_session_model.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) {
    return apiCall(() async {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.loginPath,
        data: {
          'email': email,
          'password': password,
        },
        options: SessionInterceptor.skipAuth(),
      );

      final data = response.data;
      if (data == null) {
        throw StateError('Empty login response');
      }

      return AuthSessionModel.fromJson(data);
    });
  }
}
