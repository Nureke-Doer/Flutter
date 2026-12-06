import 'dart:async';

import 'package:habit_study_tracker/domain/entities/app_user.dart';
import 'package:habit_study_tracker/domain/repositories/auth_repository.dart';

/// Авторизация «как у Firebase», но в памяти: регистрация и вход по email.
/// Нужна integration-тесту, чтобы пройти сценарий регистрации без
/// настоящего проекта Firebase и без сети.
class InMemoryAuthRepository implements AuthRepository {
  final _accounts = <String, String>{};
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  bool get supportsAccounts => true;

  void _set(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<void> registerWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    if (_accounts.containsKey(email)) {
      throw const AuthFailure(AuthErrorCode.emailInUse);
    }
    _accounts[email] = password;
    _set(AppUser(uid: 'u-$email', email: email, displayName: displayName));
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    if (_accounts[email] != password) {
      throw const AuthFailure(AuthErrorCode.wrongCredentials);
    }
    _set(AppUser(uid: 'u-$email', email: email));
  }

  @override
  Future<void> signInWithGoogle() async =>
      throw const AuthFailure(AuthErrorCode.unavailable);

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> continueAsGuest() async => _set(const AppUser.guest());

  @override
  Future<void> signOut() async => _set(null);
}
