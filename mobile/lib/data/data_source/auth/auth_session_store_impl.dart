import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:moc_mobile/core/network/auth_session_store.dart';
import 'package:moc_mobile/data/mappers/auth_session_mapper.dart';
import 'package:moc_mobile/data/models/auth_session_model.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';

class AuthSessionStoreImpl implements AuthSessionStore {
  AuthSessionStoreImpl(this._storage);

  static const _sessionKey = 'auth_session';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthSessionCredentials?> readCredentials() async {
    final session = await readSession();
    if (session == null) return null;

    return AuthSessionCredentials(
      accessToken: session.accessToken,
      tokenType: session.tokenType,
    );
  }

  @override
  Future<AuthSessionEntity?> readSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) return null;

    final json = jsonDecode(raw) as Map<String, dynamic>;
    return AuthSessionMapper.toEntity(AuthSessionModel.fromJson(json));
  }

  @override
  Future<void> saveSession(AuthSessionEntity session) async {
    final model = AuthSessionMapper.toModel(session);
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(model.toJson()),
    );
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _sessionKey);
  }
}
