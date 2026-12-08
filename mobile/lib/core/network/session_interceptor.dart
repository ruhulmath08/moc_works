import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'auth_session_store.dart';

/// Attaches the cached access token and clears the session on unauthorized responses.
class SessionInterceptor extends Interceptor {
  SessionInterceptor(this._sessionStore);

  final AuthSessionStore _sessionStore;

  static const skipAuthExtraKey = 'skipAuth';

  /// Mark a request so the interceptor does not attach Authorization.
  static Options skipAuth([Options? options]) {
    final merged = options ?? Options();
    return merged.copyWith(
      extra: <String, dynamic>{
        ...?merged.extra,
        skipAuthExtraKey: true,
      },
    );
  }

  static bool _isPublicPath(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return normalized == ApiConstants.loginPath ||
        normalized == ApiConstants.signupPath ||
        normalized.endsWith(ApiConstants.loginPath) ||
        normalized.endsWith(ApiConstants.signupPath);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra[skipAuthExtraKey] == true;
    if (skipAuth || _isPublicPath(options.path)) {
      handler.next(options);
      return;
    }

    try {
      final credentials = await _sessionStore.readCredentials();
      final token = credentials?.accessToken;
      if (token != null && token.isNotEmpty) {
        final scheme = _authorizationScheme(credentials!.tokenType);
        options.headers['Authorization'] = '$scheme $token';
      }
      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final skipAuth = err.requestOptions.extra[skipAuthExtraKey] == true;
    final isPublic = _isPublicPath(err.requestOptions.path);

    if (statusCode == 401 && !skipAuth && !isPublic) {
      await _sessionStore.clearSession();
    }

    handler.next(err);
  }

  String _authorizationScheme(String tokenType) {
    final trimmed = tokenType.trim();
    if (trimmed.isEmpty) {
      return 'Bearer';
    }
    return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
  }
}
