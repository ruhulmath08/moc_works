import 'package:dio/dio.dart';

import 'api_exception_mapper.dart';

/// Runs an API call and rethrows Dio failures as app exceptions.
Future<T> apiCall<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiExceptionMapper.fromDio(error);
  }
}
