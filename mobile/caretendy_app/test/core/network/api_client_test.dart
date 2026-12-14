import 'dart:convert';

import 'package:caretendy_app/core/network/api_client.dart';
import 'package:caretendy_app/core/storage/token_storage.dart';
import 'package:caretendy_app/features/assets/data/http_asset_repository.dart';
import 'package:caretendy_app/features/assets/domain/asset_category.dart';
import 'package:caretendy_app/features/assets/domain/asset_item.dart';
import 'package:caretendy_app/features/auth/data/http_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient', () {
    test('retries once after single-flight 401 token refresh', () async {
      final storage = InMemoryTokenStorage();
      await storage.saveTokens(
        accessToken: 'expired-access',
        refreshToken: 'valid-refresh',
      );

      var protectedCalls = 0;
      var refreshCalls = 0;

      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/refresh') {
          refreshCalls++;
          return http.Response(
            jsonEncode({
              'accessToken': 'fresh-access',
              'refreshToken': 'rotated-refresh',
            }),
            200,
          );
        }

        if (request.url.path == '/api/v1/auth/me') {
          protectedCalls++;
          final auth = request.headers['authorization'];
          if (auth == 'Bearer expired-access') {
            return http.Response(jsonEncode({'title': 'Token expired'}), 401);
          }
          expect(auth, 'Bearer fresh-access');
          return http.Response(
            jsonEncode({
              'id': 'u1',
              'displayName': 'Arthur Saka',
              'email': 'arthur@caretendy.app',
              'defaultCurrency': 'IDR',
            }),
            200,
          );
        }

        return http.Response('Not found', 404);
      });

      final client = ApiClient(
        baseUrl: 'http://10.0.2.2:5009',
        tokenStorage: storage,
        httpClient: mockHttp,
      );

      final result =
          await client.get('/api/v1/auth/me') as Map<String, dynamic>;
      expect(result['displayName'], 'Arthur Saka');
      expect(protectedCalls, 2);
      expect(refreshCalls, 1);
      expect(await storage.readAccessToken(), 'fresh-access');
      expect(await storage.readRefreshToken(), 'rotated-refresh');
    });

    test(
      'triggers onSessionExpired and clears tokens when refresh fails',
      () async {
        final storage = InMemoryTokenStorage();
        await storage.saveTokens(
          accessToken: 'expired-access',
          refreshToken: 'revoked-refresh',
        );

        var expiredCalled = false;

        final mockHttp = MockClient((request) async {
          return http.Response(
            jsonEncode({'type': 'unauthorized', 'title': 'Session expired'}),
            401,
          );
        });

        final client = ApiClient(
          baseUrl: 'http://10.0.2.2:5009',
          tokenStorage: storage,
          httpClient: mockHttp,
          onSessionExpired: () => expiredCalled = true,
        );

        await expectLater(
          () => client.get('/api/v1/auth/me'),
          throwsA(isA<ApiException>()),
        );
        expect(expiredCalled, isTrue);
        expect(await storage.readAccessToken(), isNull);
        expect(await storage.readRefreshToken(), isNull);
      },
    );

    test(
      'auto-wakes sleeping SnapDeploy container on 503 and retries request',
      () async {
        final storage = InMemoryTokenStorage();
        var wakeCalled = false;
        var healthChecks = 0;
        var loginCalls = 0;

        final mockHttp = MockClient((request) async {
          if (request.url.host == 'snapdeploy.dev' &&
              request.url.path == '/api/public/wake/caretendy-d11c5') {
            wakeCalled = true;
            return http.Response(jsonEncode({'ok': true}), 200);
          }

          if (request.url.path == '/api/v1/health/live') {
            healthChecks++;
            if (healthChecks < 2) {
              return http.Response('<html>Sleeping</html>', 503);
            }
            return http.Response(jsonEncode({'status': 'live'}), 200);
          }

          if (request.url.path == '/api/v1/auth/login') {
            loginCalls++;
            if (loginCalls == 1) {
              return http.Response(
                '<html>Container is Sleeping</html>',
                503,
                headers: const {'x-wake-page': 'true'},
              );
            }
            return http.Response(jsonEncode({'accessToken': 'ok'}), 200);
          }

          return http.Response('Not found', 404);
        });

        final client = ApiClient(
          baseUrl: 'https://caretendy-d11c5.containers.snapdeploy.app',
          tokenStorage: storage,
          httpClient: mockHttp,
          wakePollInterval: Duration.zero,
          maxWakeAttempts: 4,
        );

        final result =
            await client.post(
                  '/api/v1/auth/login',
                  body: {'email': 'a@b.com', 'password': 'pw'},
                  authenticated: false,
                )
                as Map<String, dynamic>;

        expect(wakeCalled, isTrue);
        expect(healthChecks, 2);
        expect(loginCalls, 2);
        expect(result['accessToken'], 'ok');
      },
    );

    test('returns friendly 503 message when server stays asleep', () async {
      final storage = InMemoryTokenStorage();
      final mockHttp = MockClient((request) async {
        return http.Response(
          '<html>Container is Sleeping</html>',
          503,
          headers: const {'x-wake-page': 'true'},
        );
      });

      final client = ApiClient(
        baseUrl: 'https://caretendy-d11c5.containers.snapdeploy.app',
        tokenStorage: storage,
        httpClient: mockHttp,
        wakePollInterval: Duration.zero,
        maxWakeAttempts: 2,
      );

      await expectLater(
        () => client.post(
          '/api/v1/auth/login',
          body: {'email': 'a@b.com', 'password': 'pw'},
          authenticated: false,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 503)
              .having((e) => e.code, 'code', 'server_waking')
              .having(
                (e) => e.message,
                'message',
                contains('waking up from sleep'),
              ),
        ),
      );
    });
  });

  group('HttpAuthRepository & HttpAssetRepository', () {
    test(
      'signs in, stores tokens, maps categories, and creates asset',
      () async {
        final storage = InMemoryTokenStorage();

        final mockHttp = MockClient((request) async {
          if (request.url.path == '/api/v1/auth/login') {
            return http.Response(
              jsonEncode({
                'user': {
                  'id': 'u1',
                  'displayName': 'Arthur Saka',
                  'email': 'arthur@caretendy.app',
                  'defaultCurrency': 'IDR',
                },
                'accessToken': 'jwt-access-1',
                'refreshToken': 'jwt-refresh-1',
              }),
              200,
            );
          }
          if (request.url.path == '/api/v1/categories') {
            return http.Response(
              jsonEncode([
                {
                  'id': '11111111-1111-1111-1111-111111111101',
                  'name': 'Electronics',
                  'slug': 'electronics',
                  'iconKey': 'cat_electronics',
                  'isSystem': true,
                  'sortOrder': 1,
                },
              ]),
              200,
            );
          }
          if (request.url.path == '/api/v1/assets' &&
              request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['categoryId'], '11111111-1111-1111-1111-111111111101');
            return http.Response(
              jsonEncode({
                'id': 'asset-1',
                'categoryId': body['categoryId'],
                'categoryName': 'Electronics',
                'categorySlug': 'electronics',
                'name': body['name'],
                'brand': body['brand'],
                'currencyCode': 'IDR',
                'isArchived': false,
                'totalMaintenanceCost': 0,
                'recentLogs': <Object>[],
                'updatedAt': '2026-12-14T00:00:00Z',
              }),
              201,
            );
          }
          return http.Response('Not found', 404);
        });

        final client = ApiClient(
          baseUrl: 'http://10.0.2.2:5009',
          tokenStorage: storage,
          httpClient: mockHttp,
        );

        final authRepo = HttpAuthRepository(
          apiClient: client,
          tokenStorage: storage,
        );
        final user = await authRepo.signIn(
          email: 'arthur@caretendy.app',
          password: 'password123',
        );
        expect(user.name, 'Arthur Saka');
        expect(await storage.readAccessToken(), 'jwt-access-1');

        final assetRepo = HttpAssetRepository(apiClient: client);
        final created = await assetRepo.createAsset(
          const AssetUpsertInput(
            name: 'ASUS Vivobook',
            category: AssetCategory.electronics,
            brand: 'ASUS',
          ),
        );
        expect(created.id, 'asset-1');
        expect(created.name, 'ASUS Vivobook');
        expect(created.category, AssetCategory.electronics);
      },
    );
  });
}
