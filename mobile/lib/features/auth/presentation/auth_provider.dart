import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

/// Session lifecycle states driving declarative router redirects.
enum AuthStatus { unknown, unauthenticated, authenticated }

/// Centralized authentication state controller (`Provider` + `ChangeNotifier`).
class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.repository});

  final AuthRepository repository;

  AuthStatus _status = AuthStatus.unknown;
  AuthUser? _user;
  bool _isBusy = false;
  bool _shouldShowOnboardingGuide = false;
  String? _errorMessage;
  String? _emailFieldError;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  bool get isBusy => _isBusy;
  bool get shouldShowOnboardingGuide => _shouldShowOnboardingGuide;
  String? get errorMessage => _errorMessage;
  String? get emailFieldError => _emailFieldError;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  void completeOnboardingGuide() {
    if (!_shouldShowOnboardingGuide) return;
    _shouldShowOnboardingGuide = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && _emailFieldError == null) return;
    _errorMessage = null;
    _emailFieldError = null;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_status != AuthStatus.unknown) return;
    try {
      final restored = await repository.restoreSession();
      _user = restored;
      _status = restored != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } catch (_) {
      _user = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isBusy = true;
    _errorMessage = null;
    _emailFieldError = null;
    notifyListeners();

    try {
      final signedInUser = await repository.signIn(
        email: email,
        password: password,
      );
      _user = signedInUser;
      _status = AuthStatus.authenticated;
      _shouldShowOnboardingGuide = false;
      _isBusy = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _emailFieldError = e.fieldError;
      _isBusy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Something went wrong while signing in. Please try again.';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    _emailFieldError = null;
    notifyListeners();

    try {
      final registeredUser = await repository.register(
        name: name,
        email: email,
        password: password,
      );
      _user = registeredUser;
      _status = AuthStatus.authenticated;
      _shouldShowOnboardingGuide = true;
      _isBusy = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _emailFieldError = e.fieldError;
      _isBusy = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage =
          'Unable to create your account right now. Please try again.';
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isBusy = true;
    _errorMessage = null;
    _emailFieldError = null;
    notifyListeners();

    try {
      await repository.signOut();
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _shouldShowOnboardingGuide = false;
      _isBusy = false;
      notifyListeners();
    }
  }
}
