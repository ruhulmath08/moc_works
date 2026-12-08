import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Maps [DioException] into app-level exceptions used by repositories.
class ApiExceptionMapper {
  const ApiExceptionMapper._();

  static Exception fromDio(DioException error) {
    final existing = error.error;
    if (existing is Exception) {
      return existing;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(
          error.message ?? 'No internet connection',
        );
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled');
      case DioExceptionType.badCertificate:
        return const NetworkException('Secure connection failed');
      case DioExceptionType.badResponse:
        return _fromResponse(error);
      case DioExceptionType.unknown:
        return ServerException(
          error.message ?? 'Unexpected network error',
          error.response?.statusCode,
        );
    }
  }

  static Exception _fromResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final detail = detailFromData(error.response?.data);

    if (statusCode == 401 || statusCode == 403) {
      return AuthException(
        detail ??
            (statusCode == 401
                ? 'Invalid email or password'
                : 'Access denied'),
      );
    }

    return ServerException(
      detail ?? _defaultMessage(statusCode),
      statusCode,
    );
  }

  static String? detailFromData(dynamic data) {
    if (data is Map) {
      final detail = data['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] is String) {
          return first['msg'] as String;
        }
        return detail.join(', ');
      }
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    return null;
  }

  static String _defaultMessage(int? statusCode) {
    return switch (statusCode) {
      400 => 'Bad request',
      404 => 'Resource not found',
      409 => 'Conflict',
      422 => 'Validation failed',
      429 => 'Too many requests',
      500 => 'Server error',
      502 || 503 || 504 => 'Service unavailable',
      _ => 'Request failed',
    };
  }
}
