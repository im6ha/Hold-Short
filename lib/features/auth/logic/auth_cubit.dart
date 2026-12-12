import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/auth/data/models/auth_user.dart';

part 'auth_state.dart';

/// App-wide authentication state. The router listens to it to decide between
/// the splash, login and the app itself.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState()) {
    _subscription = _repository.userChanges.listen(_onUserChanged);
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _subscription;

  /// Checks for a saved session (called once when the app starts).
  Future<void> restoreSession() async {
    try {
      _onUserChanged(await _repository.restoreSession());
    } catch (_) {
      _onUserChanged(null);
    }
  }

  Future<void> signOut() => _repository.signOut();

  void _onUserChanged(AuthUser? user) {
    if (isClosed) return;
    emit(
      user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
