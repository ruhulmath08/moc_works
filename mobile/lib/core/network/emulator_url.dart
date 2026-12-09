import 'dart:io';

import 'package:flutter/foundation.dart';

/// Rewrites host-loopback URLs so the Android emulator can reach the host machine.
///
/// `127.0.0.1` / `localhost` inside the emulator refer to the emulator itself.
/// Host services (e.g. Moc Works web on :8080) are reachable via `10.0.2.2`.
String resolveEmulatorUrl(String url) {
  if (!kDebugMode || kIsWeb || !Platform.isAndroid) return url;

  final uri = Uri.tryParse(url);
  if (uri == null) return url;

  final host = uri.host;
  if (host != '127.0.0.1' && host != 'localhost') return url;

  return uri.replace(host: '10.0.2.2').toString();
}
