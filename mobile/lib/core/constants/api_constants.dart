import 'dart:io';

import 'package:flutter/foundation.dart';

/// Base URL for the mobile backend (`api_for_app`).
///
/// Override anytime with `--dart-define=API_BASE_URL=...`.
/// On Android emulator debug builds, defaults to `10.0.2.2` (host loopback).
class ApiConstants {
  const ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;

    if (kDebugMode && !kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8001';
    }

    return 'http://127.0.0.1:8001';
  }

  // Auth
  static const String loginPath = '/api/v1/auth/login';
  static const String signupPath = '/api/v1/auth/signup';
  static const String mePath = '/api/v1/auth/me';

  // Library handoff (silent WebView into Moc Works)
  static const String handoffPath = '/api/v1/library/handoff';
}
