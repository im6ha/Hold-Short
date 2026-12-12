import 'dart:async';

import 'package:hold_short/core/analytics/analytics_service.dart';
import 'package:hold_short/core/database/session_store.dart';
import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/core/services/google_id_token_provider.dart';
import 'package:hold_short/features/auth/data/models/auth_user.dart';

typedef Clock = DateTime Function();

/// Authentication against the Flask API using JWT.
///
/// * **Access token** - short-lived JWT, sent as `Authorization: Bearer`.
/// * **Refresh token** - long-lived and single-use. It is exchanged for a new
///   pair shortly before the access token expires (or when the server says
///   `token_expired`). If the server rejects it the user is signed out.
/// * Both tokens (and the user, so the app opens offline) are kept in secure
///   storage.
///
/// [userChanges] emits the user after sign-in / registration / refresh and
/// `null` after sign-out; `AuthCubit` and the router follow it.
class AuthRepository {
  AuthRepository({
    required ApiClient api,
    required SessionStore store,
    GoogleIdTokenProvider? google,
    Clock? clock,
    AnalyticsService analytics = const AnalyticsService(),
    this.refreshMargin = const Duration(seconds: 30),
  })  : _api = api,
        _store = store,
        _google = google ?? const DisabledGoogleIdTokenProvider(),
        _analytics = analytics,
        _clock = clock ?? DateTime.now;

  static const ApiException _notSignedIn = ApiException(
    code: 'not_signed_in',
    message: 'Please sign in to continue.',
    statusCode: 401,
  );

  final ApiClient _api;
  final SessionStore _store;
  final GoogleIdTokenProvider _google;
  final AnalyticsService _analytics;
  final Clock _clock;
  Future<void> Function()? _beforeSignOut;

  /// An access token that expires within this time is refreshed first.
  final Duration refreshMargin;

  final StreamController<AuthUser?> _changes = StreamController<AuthUser?>.broadcast();

  _Session? _session;
  Future<void>? _refreshInFlight;

  Stream<AuthUser?> get userChanges => _changes.stream;
  AuthUser? get currentUser => _session?.user;
  bool get isGoogleSignInAvailable => _google.isAvailable;

  /// Allows device services (FCM) to unregister before the access token is cleared.
  void setBeforeSignOutHandler(Future<void> Function()? handler) {
    _beforeSignOut = handler;
  }

  // ------------------------------------------------------------- start-up

  /// Called once at startup. Returns the signed-in user or `null`.
  ///
  /// * saved session rejected by the server (401)  -> deleted, `null`
  /// * server unreachable                          -> the saved session is kept,
  ///   so the app (whose learning content is local) still opens offline
  Future<AuthUser?> restoreSession() async {
    final stored = await _store.read();
    if (stored == null) return null;

    final AuthUser cachedUser;
    try {
      cachedUser = AuthUser.fromJson(stored.user);
    } catch (_) {
      await _store.clear();
      return null;
    }
    _session = _Session(
      accessToken: stored.accessToken,
      refreshToken: stored.refreshToken,
      expiresAt: stored.accessTokenExpiresAt,
      user: cachedUser,
    );

    try {
      final json = await withAccessToken((token) => _api.get('/api/auth/me', token: token));
      final user = _userFrom(json);
      final session = _session;
      if (session != null) {
        _session = session.withUser(user);
        await _persist();
      }
      await _analytics.setUserId(user.id.toString());
      await _analytics.setUserProperty('user_role', user.role.name);
      return user;
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _endSession();
        return null;
      }
      final cached = _session?.user;
      await _analytics.setUserId(cached?.id.toString());
      await _analytics.setUserProperty('user_role', cached?.role.name);
      return cached;
    }
  }

  // ------------------------------------------------------------- sign in

  Future<AuthUser> register({
    required String nickname,
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      '/api/auth/register',
      body: {'nickname': nickname.trim(), 'email': email.trim(), 'password': password},
    );
    final user = await _adopt(json);
    _analytics.logEvent('sign_up', parameters: {'method': 'password'});
    return user;
  }

  Future<AuthUser> login({required String email, required String password}) async {
    final json = await _api.post(
      '/api/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    final user = await _adopt(json);
    _analytics.logEvent('login', parameters: {'method': 'password'});
    return user;
  }

  /// "Continue with Google" (OpenID Connect): creates the account on the first
  /// use and signs in afterwards. Returns `null` if the user cancelled.
  Future<AuthUser?> signInWithGoogle() async {
    final idToken = await _google.getIdToken();
    if (idToken == null) return null;
    final json = await _api.post('/api/auth/google', body: {'id_token': idToken});
    final user = await _adopt(json);
    _analytics.logEvent(json['created'] == true ? 'sign_up' : 'login', parameters: {'method': 'google'});
    return user;
  }

  Future<void> signOut() async {
    final session = _session;
    // Remove the device registration while the authenticated request can still
    // use the current access/refresh token pair.
    try {
      await _beforeSignOut?.call();
    } on Exception {
      // Sign-out must remain available even if push cleanup is unavailable.
    }
    // Local sign-out next, so the UI reacts immediately and works offline.
    await _endSession();
    await _analytics.setUserId(null);
    await _google.signOut();
    if (session == null) return;
    try {
      // Best effort: revokes the session on the server (all of its tokens).
      await _api.post('/api/auth/logout', body: {'refresh_token': session.refreshToken});
    } on ApiException {
      // Offline: the refresh token simply expires on its own.
    }
  }

  // ------------------------------------------------- authenticated requests

  /// Runs [request] with a valid access token.
  ///
  /// The token is refreshed beforehand when it is about to expire, and once
  /// more (then retried) if the server answers `token_expired`, e.g. because
  /// the device clock is wrong. Use this for every authenticated API call.
  Future<T> withAccessToken<T>(Future<T> Function(String accessToken) request) async {
    final token = await _validAccessToken();
    try {
      return await request(token);
    } on ApiException catch (error) {
      if (error.code != 'token_expired') rethrow;
      await _refresh();
      return request(await _validAccessToken());
    }
  }

  void dispose() {
    _changes.close();
  }

  // ------------------------------------------------------------ internals

  Future<String> _validAccessToken() async {
    var session = _session;
    if (session == null) throw _notSignedIn;
    if (!session.expiresAt.isAfter(_clock().add(refreshMargin))) {
      await _refresh();
      session = _session;
      if (session == null) throw _notSignedIn;
    }
    return session.accessToken;
  }

  /// Single flight: callers that need a refresh at the same time share one
  /// request. This matters because a refresh token works only once - two
  /// parallel requests with the same token would look like a replay attack
  /// to the server and end the session.
  Future<void> _refresh() {
    final running = _refreshInFlight;
    if (running != null) return running;
    final future = _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    _refreshInFlight = future;
    return future;
  }

  Future<void> _performRefresh() async {
    final session = _session;
    if (session == null) throw _notSignedIn;
    try {
      final json = await _api.post(
        '/api/auth/refresh',
        body: {'refresh_token': session.refreshToken},
      );
      // Signed out (or another account signed in) while the request was
      // running: drop the answer.
      if (!identical(_session, session)) return;
      await _adopt(json);
    } on ApiException catch (error) {
      // Revoked, expired or replayed refresh token: the session is over.
      if (error.isUnauthorized && identical(_session, session)) await _endSession();
      rethrow;
    }
  }

  /// Stores a token response (`access_token`, `refresh_token`, `expires_in`,
  /// `user`) and announces the user.
  Future<AuthUser> _adopt(Map<String, dynamic> json) async {
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    final expiresIn = json['expires_in'];
    if (access is! String || access.isEmpty || refresh is! String || refresh.isEmpty || expiresIn is! num) {
      throw const ApiException(
        code: ApiException.invalidResponseCode,
        message: 'Unexpected response from the server.',
      );
    }
    final user = _userFrom(json);
    _session = _Session(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: _clock().add(Duration(seconds: expiresIn.toInt())),
      user: user,
    );
    await _persist();
    await _analytics.setUserId(user.id.toString());
    await _analytics.setUserProperty('user_role', user.role.name);
    if (!_changes.isClosed) _changes.add(user);
    return user;
  }

  AuthUser _userFrom(Map<String, dynamic> json) {
    try {
      return AuthUser.fromJson(json['user'] as Map<String, dynamic>);
    } catch (_) {
      throw const ApiException(
        code: ApiException.invalidResponseCode,
        message: 'Unexpected response from the server.',
      );
    }
  }

  Future<void> _persist() async {
    final session = _session;
    if (session == null) return;
    try {
      await _store.save(session.toStored());
    } on Exception {
      // The user stays signed in for this run even if the keystore write fails.
    }
  }

  /// Forgets the session on this device. Announces the sign-out once: calling
  /// it again while already signed out only makes sure the store is empty.
  Future<void> _endSession() async {
    final hadSession = _session != null;
    _session = null;
    await _store.clear();
    await _analytics.setUserId(null);
    await _analytics.setUserProperty('user_role', null);
    if (hadSession && !_changes.isClosed) _changes.add(null);
  }
}

class _Session {
  const _Session({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final AuthUser user;

  _Session withUser(AuthUser user) {
    return _Session(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
      user: user,
    );
  }

  StoredSession toStored() {
    return StoredSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      accessTokenExpiresAt: expiresAt,
      user: user.toJson(),
    );
  }
}
