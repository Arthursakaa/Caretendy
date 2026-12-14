import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/auth_user.dart';
import 'auth_repository.dart';

/// Live HTTP implementation of [AuthRepository] against `/api/v1/auth/*`.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({required this.apiClient, required this.tokenStorage});

  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  @override
  Future<AuthUser?> restoreSession() async {
    final access = await tokenStorage.readAccessToken();
    final refresh = await tokenStorage.readRefreshToken();
    if ((access == null || access.isEmpty) &&
        (refresh == null || refresh.isEmpty)) {
      return null;
    }

    try {
      final json = await apiClient.get('/api/v1/auth/me');
      if (json is Map<String, dynamic>) {
        return _userFromJson(json);
      }
      return null;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await tokenStorage.clear();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final json = await apiClient.post(
        '/api/v1/auth/login',
        authenticated: false,
        body: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'deviceLabel': 'Caretendy Android',
        },
      );
      return await _handleAuthResponse(json as Map<String, dynamic>);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final json = await apiClient.post(
        '/api/v1/auth/register',
        authenticated: false,
        body: {
          'displayName': name.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'deviceLabel': 'Caretendy Android',
        },
      );
      return await _handleAuthResponse(json as Map<String, dynamic>);
    } on ApiException catch (e) {
      final fieldError = e.statusCode == 409
          ? 'This email is already registered.'
          : null;
      throw AuthException(e.message, fieldError: fieldError);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      final refreshToken = await tokenStorage.readRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await apiClient.post(
          '/api/v1/auth/logout',
          authenticated: false,
          body: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Always clear local credentials even if network logout fails.
    } finally {
      await tokenStorage.clear();
    }
  }

  Future<AuthUser> _handleAuthResponse(Map<String, dynamic> json) async {
    final accessToken = json['accessToken'] as String;
    final refreshToken = json['refreshToken'] as String;
    await tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    return _userFromJson(json['user'] as Map<String, dynamic>);
  }

  static AuthUser _userFromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      name: json['displayName'] as String,
      email: json['email'] as String,
      defaultCurrency: (json['defaultCurrency'] as String?) ?? 'IDR',
    );
  }
}
