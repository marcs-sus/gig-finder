// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

/// Outcome of a registration attempt.
class RegistrationResult {
  const RegistrationResult({required this.profileCreated, this.profileError});

  /// Whether the `users/{uid}` document was created.
  final bool profileCreated;

  /// The error that prevented the profile document from being created.
  final Object? profileError;
}

/// Owns the Firebase session and the auth actions exposed to the UI.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  }) : _authRepository = authRepository,
       _userRepository = userRepository {
    _subscription = _authRepository.authStateChanges.listen(
      _handleAuthStateChange,
    );
  }

  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _initialized = false;

  User? get user => _user;

  /// Whether the first auth-state event has been received.
  bool get isInitialized => _initialized;

  void _handleAuthStateChange(User? user) {
    _user = user;
    _initialized = true;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _authRepository.signIn(email: email, password: password);
  }

  /// Registers the account and its profile document.
  ///
  /// The Firebase account is created first. If the profile write fails, the
  /// user remains signed in and can complete the profile from the Profile
  /// screen, so no account is lost.
  Future<RegistrationResult> register({
    required String displayName,
    required String email,
    required String password,
    required String phone,
    required String city,
  }) async {
    final credential = await _authRepository.register(
      email: email,
      password: password,
      displayName: displayName,
    );

    final user = credential.user;
    if (user == null) {
      throw StateError('Account creation did not return a user.');
    }

    final now = DateTime.now();
    try {
      await _userRepository.createProfile(
        UserModel(
          uid: user.uid,
          displayName: displayName.trim(),
          phone: phone.trim(),
          city: city.trim(),
          createdAt: now,
          updatedAt: now,
        ),
      );
      return const RegistrationResult(profileCreated: true);
    } catch (error) {
      return RegistrationResult(profileCreated: false, profileError: error);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authRepository.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
