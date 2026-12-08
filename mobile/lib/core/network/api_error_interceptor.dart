import 'package:dio/dio.dart';

import 'api_exception_mapper.dart';

/// Central Dio error handler: attaches a mapped app [Exception] on [DioException.error].
class ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final mapped = ApiExceptionMapper.fromDio(err);
    handler.next(
      err.copyWith(error: mapped),
    );
  }
}
