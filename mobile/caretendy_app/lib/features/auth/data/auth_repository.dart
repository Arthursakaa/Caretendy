import '../domain/auth_user.dart';

/// Domain-level authentication error with safe user-facing copy.
class AuthException implements Exception {
  const AuthException(this.message, {this.fieldError});

  final String message;
  final String? fieldError;

  @override
  String toString() => 'AuthException($message)';
}

/// Contract for authentication & session operations.
///
/// Milestone 5 uses [MockAuthRepository]; the backend integration milestone
/// will provide an HTTP + `flutter_secure_storage` implementation against
/// `/api/v1/auth/*` without changing presentation widgets.
abstract class AuthRepository {
  Future<AuthUser?> restoreSession();

  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Local in-memory implementation for Milestone 5 UI & navigation verification.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    this.simulatedDelay = const Duration(milliseconds: 450),
    AuthUser? initialUser,
  }) : _currentUser = initialUser;

  final Duration simulatedDelay;
  AuthUser? _currentUser;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<AuthUser?> restoreSession() async {
    await _delay();
    return _currentUser;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await _delay();
    final normalizedEmail = email.trim().toLowerCase();
    if (password.trim().length < 6 ||
        normalizedEmail == 'invalid@caretendy.app') {
      throw const AuthException(
        'Invalid email or password. Please check your credentials and try again.',
      );
    }

    final displayName = _deriveNameFromEmail(normalizedEmail);
    _currentUser = AuthUser(
      id: 'local-user-1',
      name: displayName,
      email: normalizedEmail,
    );
    return _currentUser!;
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _delay();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == 'taken@caretendy.app') {
      throw const AuthException(
        'An account with this email already exists. Try signing in instead.',
        fieldError: 'This email is already registered.',
      );
    }

    _currentUser = AuthUser(
      id: 'local-user-1',
      name: name.trim(),
      email: normalizedEmail,
    );
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    await _delay();
    _currentUser = null;
  }

  static String _deriveNameFromEmail(String email) {
    final localPart = email.split('@').first;
    final words = localPart
        .split(RegExp(r'[._-]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}');
    final joined = words.join(' ');
    return joined.isEmpty ? 'Caretendy Member' : joined;
  }
}
