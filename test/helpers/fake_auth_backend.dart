import 'dart:convert';

import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A Google account the fake "Google" knows about (keyed by its ID token).
class FakeGoogleAccount {
  const FakeGoogleAccount({required this.subject, required this.email, required this.name});

  final String subject;
  final String email;
  final String name;
}

/// In-memory imitation of the Flask API (`/api/auth/*`) with the same
/// behaviour as the real one: access tokens that expire, single-use rotating
/// refresh tokens with replay detection, sessions that can be revoked, and
/// find-or-create Google sign-in.
class FakeAuthBackend {
  final Map<String, _FakeUser> _usersByEmail = {};
  final Map<String, _FakeRefreshToken> _refreshTokens = {};
  final Set<String> _revokedFamilies = {};
  final Set<String> _validAccessTokens = {};
  final Set<String> _expiredAccessTokens = {};
  final Map<String, int> _googleUserIds = {}; // subject -> user id
  int _counter = 0;
  int _nextUserId = 1;

  /// ID token -> Google account. Unknown tokens are rejected.
  final Map<String, FakeGoogleAccount> googleAccounts = {};

  int accessTtlSeconds = 900;

  /// When true every request fails like a missing connection.
  bool offline = false;

  /// Paths of all requests received, in order.
  final List<String> requests = [];

  int get refreshCalls => requests.where((path) => path == '/api/auth/refresh').length;

  http.Client get client => MockClient(_handle);

  // --------------------------------------------------------- test helpers

  int addUser({required String email, required String nickname, required String password}) {
    final user = _FakeUser(_nextUserId++, email.toLowerCase(), nickname, password);
    _usersByEmail[user.email] = user;
    return user.id;
  }

  /// Registers a session the way a login would, without any request.
  ({String access, String refresh}) issueSession(int userId, {String? family}) {
    final tokens = _issue(userId, family ?? 'family-${_counter++}');
    return (access: tokens.access, refresh: tokens.refresh);
  }

  /// The server's clock moves on: every access token issued so far expires.
  void expireAccessTokens() {
    _expiredAccessTokens.addAll(_validAccessTokens);
    _validAccessTokens.clear();
  }

  bool isRefreshTokenRevoked(String refreshToken) {
    final record = _refreshTokens[refreshToken];
    return record == null || _revokedFamilies.contains(record.family);
  }

  /// A saved session as the app would have stored it.
  StoredSession storedSessionFor(int userId, {DateTime? expiresAt}) {
    final tokens = issueSession(userId);
    final user = _usersByEmail.values.firstWhere((u) => u.id == userId);
    return StoredSession(
      accessToken: tokens.access,
      refreshToken: tokens.refresh,
      accessTokenExpiresAt: expiresAt ?? DateTime.now().add(const Duration(minutes: 10)),
      user: user.toJson(),
    );
  }

  // -------------------------------------------------------------- handler

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request.url.path);
    if (offline) throw http.ClientException('connection refused');

    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    switch (request.url.path) {
      case '/api/auth/register':
        final email = (body['email'] as String).trim().toLowerCase();
        if (_usersByEmail.containsKey(email)) {
          return _error(409, 'email_taken', 'An account with this email already exists.',
              {'email': 'An account with this email already exists.'});
        }
        final id = addUser(
          email: email,
          nickname: body['nickname'] as String,
          password: body['password'] as String,
        );
        return _session(_userById(id), 201);

      case '/api/auth/login':
        final user = _usersByEmail[(body['email'] as String).trim().toLowerCase()];
        if (user == null || user.password == null || user.password != body['password']) {
          return _error(401, 'invalid_credentials', 'Incorrect email or password.');
        }
        return _session(user, 200);

      case '/api/auth/refresh':
        return _refresh(body['refresh_token'] as String?);

      case '/api/auth/logout':
        final record = _refreshTokens[body['refresh_token']];
        if (record != null) _revokedFamilies.add(record.family);
        return _json(200, {'status': 'ok'});

      case '/api/auth/google':
        return _google(body['id_token'] as String?);

      case '/api/auth/me':
        final header = request.headers['Authorization'] ?? '';
        final token = header.startsWith('Bearer ') ? header.substring(7) : '';
        if (_expiredAccessTokens.contains(token)) {
          return _error(401, 'token_expired', 'Your access token has expired.');
        }
        final userId = _accessTokenOwners[token];
        if (!_validAccessTokens.contains(token) || userId == null) {
          return _error(401, 'invalid_token', 'Invalid authentication token.');
        }
        return _json(200, {'user': _userById(userId).toJson()});
    }
    return _error(404, 'not_found', 'Not found.');
  }

  http.Response _refresh(String? token) {
    final record = token == null ? null : _refreshTokens[token];
    if (record == null) {
      return _error(401, 'invalid_refresh_token', 'Your session is no longer valid. Please sign in again.');
    }
    if (_revokedFamilies.contains(record.family)) {
      return _error(401, 'refresh_token_reused', 'Your session is no longer valid. Please sign in again.');
    }
    if (record.used) {
      _revokedFamilies.add(record.family); // replay: kill the whole session
      return _error(401, 'refresh_token_reused', 'Your session is no longer valid. Please sign in again.');
    }
    record.used = true;
    return _tokenResponse(_userById(record.userId), 200, family: record.family);
  }

  http.Response _google(String? idToken) {
    final account = idToken == null ? null : googleAccounts[idToken];
    if (account == null) {
      return _error(401, 'invalid_google_token', 'Google sign-in failed. Please try again.');
    }
    final knownId = _googleUserIds[account.subject];
    if (knownId != null) return _tokenResponse(_userById(knownId), 200, extra: {'created': false});

    if (_usersByEmail.containsKey(account.email)) {
      return _error(409, 'email_in_use',
          'An account with this email already exists. Please sign in with your email and password.');
    }
    final user = _FakeUser(_nextUserId++, account.email, account.name, null, google: true);
    _usersByEmail[user.email] = user;
    _googleUserIds[account.subject] = user.id;
    return _tokenResponse(user, 201, extra: {'created': true});
  }

  // -------------------------------------------------------------- tokens

  final Map<String, int> _accessTokenOwners = {};

  _Tokens _issue(int userId, String family) {
    final n = _counter++;
    final access = 'access-$userId-$n';
    final refresh = 'refresh-$userId-$n';
    _validAccessTokens.add(access);
    _accessTokenOwners[access] = userId;
    _refreshTokens[refresh] = _FakeRefreshToken(userId, family);
    return _Tokens(access, refresh);
  }

  _FakeUser _userById(int id) => _usersByEmail.values.firstWhere((u) => u.id == id);

  http.Response _session(_FakeUser user, int status) => _tokenResponse(user, status);

  http.Response _tokenResponse(_FakeUser user, int status, {String? family, Map<String, dynamic>? extra}) {
    final tokens = _issue(user.id, family ?? 'family-${_counter++}');
    return _json(status, {
      'access_token': tokens.access,
      'refresh_token': tokens.refresh,
      'token_type': 'Bearer',
      'expires_in': accessTtlSeconds,
      'user': user.toJson(),
      ...?extra,
    });
  }

  http.Response _json(int status, Map<String, dynamic> body) {
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }

  http.Response _error(int status, String code, String message, [Map<String, String>? fields]) {
    return _json(status, {
      'error': {'code': code, 'message': message, if (fields != null) 'fields': fields},
    });
  }
}

class _Tokens {
  const _Tokens(this.access, this.refresh);

  final String access;
  final String refresh;
}

class _FakeRefreshToken {
  _FakeRefreshToken(this.userId, this.family);

  final int userId;
  final String family;
  bool used = false;
}

class _FakeUser {
  _FakeUser(this.id, this.email, this.nickname, this.password, {this.google = false});

  final int id;
  final String email;
  final String nickname;
  final String? password;
  final bool google;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'nickname': nickname,
        'role': 'regular',
        'providers': [if (password != null) 'password', if (google) 'google'],
      };
}

/// Stands in for the native Google Sign-In SDK.
class FakeGoogleIdTokenProvider implements GoogleIdTokenProvider {
  FakeGoogleIdTokenProvider({this.isAvailable = true});

  @override
  final bool isAvailable;

  /// The ID token "Google" hands out; `null` means the user cancelled.
  String? nextToken;

  /// Thrown instead of returning a token.
  Object? error;

  int getTokenCalls = 0;
  int signOutCalls = 0;

  @override
  Future<String?> getIdToken() async {
    getTokenCalls++;
    final failure = error;
    if (failure != null) throw failure;
    return nextToken;
  }

  @override
  Future<void> signOut() async => signOutCalls++;
}
