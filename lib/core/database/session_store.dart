import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What is kept on the device between app runs.
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
    required this.user,
  });

  factory StoredSession.fromJson(Map<String, dynamic> json) {
    return StoredSession(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      accessTokenExpiresAt: DateTime.parse(json['access_expires_at'] as String),
      user: Map<String, dynamic>.from(json['user'] as Map),
    );
  }

  /// Short-lived JWT sent with every API call.
  final String accessToken;

  /// Long-lived, single-use token that is exchanged for a new pair.
  final String refreshToken;
  final DateTime accessTokenExpiresAt;

  /// The user as JSON, so the app can start offline.
  final Map<String, dynamic> user;

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'access_expires_at': accessTokenExpiresAt.toUtc().toIso8601String(),
        'user': user,
      };
}

/// Where the signed-in session is kept.
abstract class SessionStore {
  Future<StoredSession?> read();

  Future<void> save(StoredSession session);

  Future<void> clear();
}

/// Keychain (iOS) / Keystore-backed storage (Android). Tokens never go into
/// plain SharedPreferences.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  // Version 2 of the layout: one JSON document with both tokens.
  static const String _key = 'session.v2';
  // Keys written by the previous release (single token); removed on clear().
  static const List<String> _legacyKeys = ['session.token', 'session.user'];

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      return StoredSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Exception {
      // A corrupted keystore / unreadable data must never lock the user out.
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> save(StoredSession session) {
    return _storage.write(key: _key, value: jsonEncode(session.toJson()));
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
    for (final legacy in _legacyKeys) {
      await _storage.delete(key: legacy);
    }
  }
}

/// In-memory implementation for tests.
class MemorySessionStore implements SessionStore {
  StoredSession? _session;

  @override
  Future<StoredSession?> read() async => _session;

  @override
  Future<void> save(StoredSession session) async => _session = session;

  @override
  Future<void> clear() async => _session = null;
}
