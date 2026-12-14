import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../storage/token_storage.dart';

/// Structured error parsed from Caretendy's RFC 7807 Problem Details API.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.code,
    this.fieldErrors = const {},
  });

  final int statusCode;
  final String message;
  final String? code;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => 'ApiException($statusCode, $code: $message)';
}

/// Centralized HTTP client for `/api/v1/*` with Bearer token injection,
/// single-flight 401 refresh + retry, and Problem Details parsing.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.tokenStorage,
    http.Client? httpClient,
    this.onSessionExpired,
    this.requestTimeout = const Duration(seconds: 20),
    this.wakePollInterval = const Duration(seconds: 3),
    this.maxWakeAttempts = 25,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final TokenStorage tokenStorage;
  final http.Client _http;
  void Function()? onSessionExpired;
  final Duration requestTimeout;
  final Duration wakePollInterval;
  final int maxWakeAttempts;

  Completer<bool>? _refreshCompleter;
  Completer<bool>? _wakeCompleter;

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(queryParameters: queryParameters);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
  }) => _send(
    method: 'GET',
    path: path,
    queryParameters: queryParameters,
    authenticated: authenticated,
  );

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send(
    method: 'POST',
    path: path,
    body: body,
    authenticated: authenticated,
  );

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send(
    method: 'PUT',
    path: path,
    body: body,
    authenticated: authenticated,
  );

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send(
    method: 'PATCH',
    path: path,
    body: body,
    authenticated: authenticated,
  );

  Future<dynamic> delete(String path, {bool authenticated = true}) =>
      _send(method: 'DELETE', path: path, authenticated: authenticated);

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
    required bool authenticated,
    bool isRetry = false,
    bool hasWokenRetry = false,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = <String, String>{
      HttpHeaders.acceptHeader: 'application/json',
      if (body != null)
        HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
    };

    if (authenticated) {
      final token = await tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
      }
    }

    http.Response response;
    try {
      response = await _executeRaw(
        method: method,
        uri: uri,
        headers: headers,
        encodedBody: body != null ? jsonEncode(body) : null,
      ).timeout(requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        code: 'timeout',
        message: 'Request timed out. The server may be busy—please try again.',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Unable to reach Caretendy server. Check your connection.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Network request failed. Please try again.',
      );
    }

    // Automatically wake sleeping SnapDeploy free-tier containers on 503
    // and transparently retry the request once the container is live.
    if (response.statusCode == 503 &&
        !hasWokenRetry &&
        _isSnapDeploySleeping(uri, response)) {
      final woke = await _wakeSnapDeployContainer(uri);
      if (woke) {
        return _send(
          method: method,
          path: path,
          queryParameters: queryParameters,
          body: body,
          authenticated: authenticated,
          isRetry: isRetry,
          hasWokenRetry: true,
        );
      }
    }

    // Attempt one single-flight refresh on 401 for protected endpoints.
    if (response.statusCode == 401 && authenticated && !isRetry) {
      final refreshed = await _tryRefreshSession();
      if (refreshed) {
        return _send(
          method: method,
          path: path,
          queryParameters: queryParameters,
          body: body,
          authenticated: authenticated,
          isRetry: true,
          hasWokenRetry: hasWokenRetry,
        );
      }
      onSessionExpired?.call();
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.statusCode == 204 || response.body.trim().isEmpty) {
        return null;
      }
      return jsonDecode(response.body);
    }

    throw _parseError(response);
  }

  Future<http.Response> _executeRaw({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    String? encodedBody,
  }) {
    return switch (method) {
      'GET' => _http.get(uri, headers: headers),
      'POST' => _http.post(uri, headers: headers, body: encodedBody),
      'PUT' => _http.put(uri, headers: headers, body: encodedBody),
      'PATCH' => _http.patch(uri, headers: headers, body: encodedBody),
      'DELETE' => _http.delete(uri, headers: headers),
      _ => throw UnsupportedError('Unsupported HTTP method: $method'),
    };
  }

  Future<bool> _tryRefreshSession() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await tokenStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await tokenStorage.clear();
        completer.complete(false);
        return false;
      }

      final response = await _http.post(
        _buildUri('/api/v1/auth/refresh'),
        headers: const {
          HttpHeaders.acceptHeader: 'application/json',
          HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
        },
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final newAccess = json['accessToken'] as String?;
        final newRefresh = json['refreshToken'] as String?;
        if (newAccess != null && newRefresh != null) {
          await tokenStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          completer.complete(true);
          return true;
        }
      }

      await tokenStorage.clear();
      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  bool _isSnapDeploySleeping(Uri uri, http.Response response) {
    final wakeHeader = response.headers['x-wake-page']?.toLowerCase();
    return wakeHeader == 'true' ||
        uri.host.endsWith('.containers.snapdeploy.app') ||
        uri.host.endsWith('.containers.snapdeploy.dev');
  }

  Future<bool> _wakeSnapDeployContainer(Uri requestUri) async {
    if (_wakeCompleter != null) {
      return _wakeCompleter!.future;
    }

    final completer = Completer<bool>();
    _wakeCompleter = completer;

    try {
      final parts = requestUri.host.split('.');
      if (parts.length < 3 || parts.first.isEmpty) {
        completer.complete(false);
        return false;
      }

      final subdomain = parts.first;
      final wakeUri = Uri.https('snapdeploy.dev', '/api/public/wake/$subdomain');
      try {
        await _http.post(
          wakeUri,
          headers: const {
            HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
            HttpHeaders.acceptHeader: 'application/json',
          },
        );
      } catch (_) {
        // Continue polling health endpoint in case wake was already triggered.
      }

      final healthUri = _buildUri('/api/v1/health/live');
      for (var attempt = 0; attempt < maxWakeAttempts; attempt++) {
        if (wakePollInterval > Duration.zero) {
          await Future<void>.delayed(wakePollInterval);
        }
        try {
          final probe = await _http.get(
            healthUri,
            headers: const {HttpHeaders.acceptHeader: 'application/json'},
          );
          if (probe.statusCode != 503) {
            completer.complete(true);
            return true;
          }
        } catch (_) {
          // Container still booting.
        }
      }

      completer.complete(false);
      return false;
    } catch (_) {
      completer.complete(false);
      return false;
    } finally {
      _wakeCompleter = null;
    }
  }

  ApiException _parseError(http.Response response) {
    if (response.statusCode == 503) {
      return const ApiException(
        statusCode: 503,
        code: 'server_waking',
        message:
            'Caretendy server is waking up from sleep. Please wait a moment and try again.',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final title =
            (decoded['title'] as String?) ??
            (decoded['detail'] as String?) ??
            'Request failed (${response.statusCode}).';
        final type = decoded['type'] as String?;
        final rawErrors = decoded['errors'];
        final fieldErrors = <String, List<String>>{};
        if (rawErrors is Map<String, dynamic>) {
          for (final entry in rawErrors.entries) {
            if (entry.value is List) {
              fieldErrors[entry.key] = (entry.value as List)
                  .map((e) => e.toString())
                  .toList();
            }
          }
        }
        return ApiException(
          statusCode: response.statusCode,
          code: type,
          message: title,
          fieldErrors: fieldErrors,
        );
      }
    } catch (_) {
      // Fall through to generic message
    }
    return ApiException(
      statusCode: response.statusCode,
      message: 'Request failed with status ${response.statusCode}.',
    );
  }

  void dispose() {
    _http.close();
  }
}
