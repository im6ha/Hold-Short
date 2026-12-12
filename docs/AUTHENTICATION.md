# Authentication: design and technical decisions

Hold Short signs users in with **e-mail + password** or **Google (OpenID Connect)**. Both end in the same
place: a pair of **JWT-based tokens** that the app uses to talk to the Flask API.

## 1. Flows

```
E-mail / password                                   Google (OpenID Connect)
-----------------                                   -----------------------
App ── POST /register or /login ──► API              App ── Google SDK (account chooser) ──► Google
App ◄── access JWT + refresh token ── API           App ◄── Google ID token (RS256 JWT) ── Google
                                                    App ── POST /google {id_token} ──► API ── verifies against Google's public keys
                                                    App ◄── access JWT + refresh token ── API  (creates the account on first use)

Every API call:     Authorization: Bearer <access JWT>        (15 minutes)
Access expired:     POST /refresh {refresh_token}  ->  NEW access JWT + NEW refresh token   (old one is dead)
Sign out:           POST /logout {refresh_token}   ->  the session is revoked on the server
```

## 2. The tokens

| | Access token | Refresh token |
|---|---|---|
| Format | **JWT**, HS256 | opaque random string (384 bit) |
| Lifetime | 15 min (`ACCESS_TOKEN_TTL_SECONDS`) | 30 days (`REFRESH_TOKEN_TTL_SECONDS`) |
| Purpose | authorises API calls | obtains a new pair |
| Stored on server | no (stateless) | yes, **SHA-256 hash only**, in `refresh_tokens` |
| Reusable | until it expires | **once** (rotated on every use) |
| Stored on device | secure storage | secure storage |

Access token claims: `iss` (`hold-short-api`), `aud` (`hold-short-app`), `sub` (user id), `iat`, `exp`,
`jti` (unique id), `typ` (`access`). The server rejects a token unless **all** of these validate:
signature, algorithm (pinned to HS256 - `none` and other algorithms are refused), issuer, audience,
expiry, presence of every claim above, and `typ == "access"`.

## 3. Decisions

| # | Decision | Why | Trade-off / alternative |
|---|---|---|---|
| D1 | **Two tokens**: short-lived access JWT + long-lived rotating refresh token | A leaked access token is useful for 15 minutes only, while the user stays signed in for weeks without typing a password. | More moving parts than one long-lived token (what the first version had). |
| D2 | Access JWT signed with **HS256** and `SECRET_KEY` (>= 32 chars enforced) | One service both issues and verifies tokens, so a shared secret is the simplest secure choice. | If other services must verify tokens without being able to mint them, switch to RS256/EdDSA with a key pair. |
| D3 | Refresh token is **opaque and stored hashed**, not a JWT | It has to be revocable and single-use, so the server needs a database row anyway; an opaque random value reveals nothing and cannot be forged. A fast SHA-256 is enough because the input is random, not a password. | Needs a DB lookup on refresh (once per 15 min per device). |
| D4 | **Rotation + reuse detection** with *token families* | Each login creates a family; each refresh replaces the token inside it. Presenting an already-used token means it was copied, so the **whole family is revoked** and the user must sign in again. The compare-and-set `UPDATE ... WHERE revoked_at IS NULL` makes this safe under concurrency. | If the response of a refresh is lost (network drop) and the app retries with the old token, the user is signed out. There is deliberately **no grace window**; the client prevents most self-inflicted replays with a single-flight refresh (D12). |
| D5 | **Logout revokes the session server side** (`/logout`), and the app wipes its tokens first | Immediate UI response, works offline. | The already-issued access token stays valid until it expires (max 15 min - inherent to stateless JWTs). If the device is offline the server call is skipped and the refresh token just expires. |
| D6 | Google: **native Google Sign-In SDK -> ID token -> backend verifies it** | Best mobile UX (system account chooser), no browser redirect or custom URL scheme handling, and the backend - not the app - decides who is signed in. The ID token is exactly the OpenID Connect artifact. | No `nonce` (the plugin does not expose it), so replay protection relies on TLS, the 1-hour token expiry and the audience check. If you need a nonce, use authorization-code + PKCE (e.g. `flutter_appauth`). |
| D7 | The backend verifies the ID token with **PyJWT + its own JWKS cache** instead of the `google-auth` library | No extra dependency, and the key source is injectable, so the whole verifier is tested offline with a locally generated RSA key. | We maintain ~60 lines of verification code. They follow Google's documented rules (below). |
| D8 | What is checked on a Google ID token | Signature **RS256** (algorithm pinned, `kid` must be a Google key), `aud` must be one of **our** client ids, `iss` is `https://accounts.google.com` or `accounts.google.com`, `exp`/`iat` (10 s leeway), `sub` present, `email` present and **`email_verified` is true**. | |
| D9 | Google's public keys are **cached** (1 h), refreshed early when an unknown `kid` appears (key rotation, at most every 30 s), and **stale keys keep working** if Google is unreachable | Avoids a network call per login and survives short outages. | Unreachable Google with no cached key -> `503 google_unavailable` (not a misleading 401). |
| D10 | `aud` = the OAuth **Web application** client id, passed to the SDK as `serverClientId` and listed in `GOOGLE_CLIENT_IDS` | With `serverClientId` set, Google addresses the ID token to the server client on Android and iOS alike, so the backend checks one id. The Android/iOS client ids only identify the app to the SDK. | Several ids may be configured (comma separated). |
| D11 | **One endpoint for Google login and registration** (`POST /api/auth/google`, find-or-create) | That is how "Continue with Google" works: the user does not choose. `201 + created:true` for a new account, `200` for an existing one. The account is matched by Google's stable **`sub`**, never by e-mail (users can change their address). | New Google users cannot choose a nickname at sign-up; it comes from Google (`given_name`, then `name`, then the e-mail's local part). |
| D12 | **Client refresh strategy**: proactive (30 s before expiry) + reactive (once on `token_expired`), **single flight**, and a rejected refresh signs the user out | Parallel requests must share ONE refresh, because a refresh token works only once (otherwise D4 would log the user out). Network errors never sign the user out - only an explicit 401 does. | |
| D13 | **No automatic linking** of a Google login to an existing password account with the same e-mail -> `409 email_in_use` | Local e-mails are *not verified*. Linking by e-mail would let an attacker who registered `victim@gmail.com` with their own password keep access after the victim later signs in with Google (**account pre-hijacking**). | A user with a password account cannot use Google with that address (they get a clear message). A safe extension: an authenticated "connect Google" endpoint, or e-mail verification at registration, then link. The reverse conflict (a squatter registering first) is also possible; verification would fix it. |
| D14 | Google users have **no password** (`users.password_hash` is NULL) and a generic login error | `Incorrect email or password` for "unknown e-mail", "wrong password" and "Google-only account" alike (plus a dummy hash check for equal timing), so the response does not reveal which accounts exist. | Registration still answers `409 email_taken`, which does reveal that an address has an account (needed for usable forms); it is rate limited. |
| D15 | **Data model**: `identities(provider, subject)` and `refresh_tokens` tables, `users.password_hash` nullable | `identities` is provider-agnostic (Apple, GitHub... later). Constraints: `UNIQUE(provider, subject)`, `UNIQUE(user_id, provider)`; deleting a user cascades to identities and sessions. | |
| D16 | **Schema migration** with `PRAGMA user_version` (v1 -> v2) | Databases from the previous release upgrade in place: SQLite cannot drop `NOT NULL`, so `users` is rebuilt (the documented method), keeping ids and password hashes. A test asserts that the migrated schema equals a fresh one. | |
| D17 | **Device storage**: `flutter_secure_storage` (Keychain / Android Keystore), one JSON document; the user is stored too | Tokens never touch plain SharedPreferences; the app can start offline. Corrupt data is treated as "signed out". | iOS Keychain items can survive an uninstall; the router shows onboarding first and the session is verified on start. |
| D18 | **Rate limiting** in process memory (login 10/min, register 5/min, refresh 30/min, Google 10/min per IP) | Slows credential stuffing without new infrastructure. | Per process only. Behind several workers or a reverse proxy, use a shared store (Redis) and `ProxyFix`, otherwise all users share the proxy's IP. |
| D19 | **Breaking API change** from the first version (`token` -> `access_token` + `refresh_token` + `expires_in`) | Required for refresh. Old 7-day tokens are simply rejected, so users sign in once more. | |

## 4. Google Cloud setup (one time)

1. <https://console.cloud.google.com> -> create/select a project -> **APIs & Services -> OAuth consent screen** (External, add the `email` and `profile` scopes; add test users while in *Testing*).
2. **Credentials -> Create credentials -> OAuth client ID -> Web application.** Copy its id. This is the *server client id*:
   * backend: `GOOGLE_CLIENT_IDS=<id>`
   * app: `--dart-define=GOOGLE_SERVER_CLIENT_ID=<id>`
3. **Android** - create an OAuth client of type *Android* with your package name and the **SHA-1** of your signing key
   (debug: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`).
   No `google-services.json` is needed. A wrong package/SHA-1 shows up as `sign_in_failed` (error code 10).
4. **iOS** - create an OAuth client of type *iOS* with the bundle id, then in `ios/Runner/Info.plist`:
   ```xml
   <key>GIDClientID</key><string>IOS_CLIENT_ID.apps.googleusercontent.com</string>
   <key>CFBundleURLTypes</key>
   <array><dict><key>CFBundleURLSchemes</key>
     <array><string>com.googleusercontent.apps.IOS_CLIENT_ID_NUMBER_PART</string></array></dict></array>
   ```
5. Run: `flutter run --dart-define=API_BASE_URL=... --dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>`.
   Without `GOOGLE_SERVER_CLIENT_ID` the "Continue with Google" button is simply not shown.
6. Before release replace the placeholder "G" with Google's official sign-in button asset (their branding guidelines require it).

## 5. What has and has not been verified

* **Verified by running it**: the Flask backend - 68 unit tests (passwords, JWT validation incl. forged/`alg:none`/wrong
  issuer/audience/type tokens, refresh rotation, replay detection and its effect on other sessions, logout,
  expiry cleanup, Google verification, migration from the v1 database) and a manual HTTP test with `curl`.
* **Google verification** is tested with tokens signed by a locally generated RSA key and a fake key set that
  mimics Google's JWKS (valid, wrong audience/issuer, expired, unverified e-mail, forged signature, unknown `kid`,
  HS256 tricks, key rotation, caching, Google offline). It has **not** been run against real Google.
* **Not verified**: the Flutter code (no Flutter SDK was available when it was written) - run
  `flutter analyze && flutter test`. The native Google Sign-In dialog needs a real device/emulator with your
  OAuth clients.

## 6. Known limitations / next steps

* No e-mail verification, password reset or "change password"; no "connect Google to my account" (see D13).
* Nickname cannot be edited yet (needs `PATCH /api/auth/me`).
* No "sign out of all devices" endpoint (the data model supports it: revoke all families of a user).
* Learning progress is still stored per device, not per account.
* Use HTTPS in production, a real `SECRET_KEY`, and a shared rate-limit store when running several workers.
