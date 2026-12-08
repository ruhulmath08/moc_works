import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:moc_mobile/core/logging/app_logger.dart';

/// Logs Dio request / response / error payloads as JSON in debug builds only.
class DioLoggingInterceptor extends Interceptor {
  static const _tag = 'Dio';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.json(
        {
          'type': 'request',
          'method': options.method,
          'url': options.uri.toString(),
          'headers': _sanitizeHeaders(options.headers),
          'queryParameters': options.queryParameters,
          'data': _serializeBody(options.data),
        },
        tag: _tag,
        label: '→ REQUEST',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.json(
        {
          'type': 'response',
          'method': response.requestOptions.method,
          'url': response.requestOptions.uri.toString(),
          'statusCode': response.statusCode,
          'headers': response.headers.map,
          'data': _serializeBody(response.data),
        },
        tag: _tag,
        label: '← RESPONSE',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      AppLogger.json(
        {
          'type': 'error',
          'method': err.requestOptions.method,
          'url': err.requestOptions.uri.toString(),
          'statusCode': err.response?.statusCode,
          'message': err.message,
          'headers': err.response?.headers.map,
          'data': _serializeBody(err.response?.data),
        },
        tag: _tag,
        label: '✖ ERROR',
      );
    }
    handler.next(err);
  }

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = <String, dynamic>{};
    headers.forEach((key, value) {
      if (key.toLowerCase() == 'authorization') {
        sanitized[key] = '***';
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  Object? _serializeBody(Object? data) {
    if (data == null) return null;
    if (data is Map || data is List || data is String || data is num || data is bool) {
      return data;
    }
    if (data is FormData) {
      return {
        'formData': {
          'fields': {
            for (final field in data.fields) field.key: field.value,
          },
          'files': [
            for (final file in data.files)
              {
                'key': file.key,
                'filename': file.value.filename,
                'contentType': file.value.contentType?.toString(),
              },
          ],
        },
      };
    }
    return data.toString();
  }
}
