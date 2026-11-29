// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import 'auth_provider.dart';

/// Keeps the signed-in user's profile in sync with Firestore.
class UserProvider extends ChangeNotifier {
  UserProvider({
    required UserRepository userRepository,
    required AuthProvider authProvider,
  }) : _userRepository = userRepository,
       _authProvider = authProvider {
    _authProvider.addListener(_handleAuthChanged);
    _handleAuthChanged();
  }

  final UserRepository _userRepository;
  final AuthProvider _authProvider;

  StreamSubscription<UserModel?>? _subscription;
  String? _uid;
  UserModel? _profile;
  bool _loading = false;
  Object? _error;

  UserModel? get profile => _profile;
  bool get loading => _loading;
  Object? get error => _error;
  String? get uid => _uid;

  void _handleAuthChanged() {
    final uid = _authProvider.user?.uid;
    if (uid == _uid) {
      return;
    }

    _uid = uid;
    _subscription?.cancel();
    _subscription = null;
    _profile = null;
    _error = null;

    if (uid == null) {
      _loading = false;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    _subscription = _userRepository
        .streamUser(uid)
        .listen(
          (profile) {
            _profile = profile;
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object error) {
            _loading = false;
            _error = error;
            notifyListeners();
          },
        );
  }

  /// Creates or updates the signed-in user's profile.
  Future<void> saveProfile({
    required String displayName,
    required String phone,
    required String city,
  }) async {
    final uid = _uid;
    if (uid == null) {
      throw StateError('No authenticated user.');
    }

    final now = DateTime.now();
    final current = _profile;

    if (current == null) {
      await _userRepository.createProfile(
        UserModel(
          uid: uid,
          displayName: displayName.trim(),
          phone: phone.trim(),
          city: city.trim(),
          createdAt: now,
          updatedAt: now,
        ),
      );
      return;
    }

    await _userRepository.updateProfile(
      UserModel(
        uid: uid,
        displayName: displayName.trim(),
        phone: phone.trim(),
        city: city.trim(),
        createdAt: current.createdAt,
        updatedAt: now,
      ),
    );
  }

  @override
  void dispose() {
    _authProvider.removeListener(_handleAuthChanged);
    _subscription?.cancel();
    super.dispose();
  }
}
