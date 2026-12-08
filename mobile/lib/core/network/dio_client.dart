import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'api_error_interceptor.dart';
import 'auth_session_store.dart';
import 'dio_logging_interceptor.dart';
import 'session_interceptor.dart';

Dio createDio({
  required AuthSessionStore sessionStore,
  String? baseUrl,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: const {
        Headers.contentTypeHeader: Headers.jsonContentType,
        Headers.acceptHeader: Headers.jsonContentType,
      },
    ),
  );

  // Session first (may clear token on 401), then map errors centrally.
  // Logging is debug-only and runs last so it sees final request/response.
  dio.interceptors.addAll([
    SessionInterceptor(sessionStore),
    ApiErrorInterceptor(),
    if (kDebugMode) DioLoggingInterceptor(),
  ]);
  return dio;
}
