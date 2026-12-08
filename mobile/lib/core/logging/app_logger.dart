import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Thin debug-only logger. No-ops outside [kDebugMode].
abstract final class AppLogger {
  static const _name = 'MocMobile';

  static void d(String message, {String? tag}) {
    if (!kDebugMode) return;
    developer.log(message, name: tag ?? _name);
  }

  static void i(String message, {String? tag}) {
    if (!kDebugMode) return;
    developer.log(message, name: tag ?? _name, level: 800);
  }

  static void w(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: tag ?? _name,
      level: 900,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void e(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: tag ?? _name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Pretty-prints [payload] as JSON in debug builds only.
  static void json(Object? payload, {String? tag, String label = 'log'}) {
    if (!kDebugMode) return;
    d('$label\n${prettyJson(payload)}', tag: tag);
  }

  static String prettyJson(Object? value) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return value.toString();
    }
  }
}
