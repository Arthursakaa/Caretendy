import 'package:caretendy_app/app/app.dart';
import 'package:caretendy_app/features/assets/data/asset_repository.dart';
import 'package:caretendy_app/features/assets/domain/asset_category.dart';
import 'package:caretendy_app/features/assets/domain/asset_item.dart';
import 'package:caretendy_app/features/assets/presentation/assets_provider.dart';
import 'package:caretendy_app/features/auth/data/auth_repository.dart';
import 'package:caretendy_app/features/auth/domain/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AssetsProvider unit tests', () {
    test('loads seed assets, searches, filters, creates, updates, archives, and deletes', () async {
      final provider = AssetsProvider(
        repository: MockAssetRepository(simulatedDelay: Duration.zero),
      );

      await provider.loadAssets();
      expect(provider.activeAssetCount, 4);
      expect(provider.dueSoonOrOverdueCount, 2);

      // Search by brand/name
      provider.setSearchQuery('Daikin');
      expect(provider.filteredAssets.length, 1);
      expect(provider.filteredAssets.first.name, 'Daikin Inverter AC');
      provider.setSearchQuery('');

      // Filter by category
      provider.setSelectedCategory(AssetCategory.electronics);
      expect(provider.filteredAssets.length, 2);
      provider.setSelectedCategory(null);

      // Create new asset
      final created = await provider.createAsset(
        const AssetUpsertInput(
          name: 'Standing Desk',
          category: AssetCategory.furniture,
          brand: 'Fantech',
          purchasePrice: 3200000,
        ),
      );
      expect(created, isNotNull);
      expect(provider.activeAssetCount, 5);

      // Update asset
      final updated = await provider.updateAsset(
        created!.id,
        const AssetUpsertInput(
          name: 'Standing Desk Pro',
          category: AssetCategory.furniture,
          brand: 'Fantech',
        ),
      );
      expect(updated?.name, 'Standing Desk Pro');

      // Archive hides from default filtered list
      await provider.setArchived(created.id, archived: true);
      expect(provider.activeAssetCount, 4);
      expect(provider.archivedAssets.length, 1);
      expect(provider.filteredAssets.length, 4);

      // Show archived reveals it
      provider.setShowArchived(true);
      expect(provider.filteredAssets.length, 5);

      // Permanent delete
      await provider.deleteAsset(created.id);
      expect(provider.allAssets.length, 4);
    });
  });

  group('Milestone 6 Home Dashboard & Assets CRUD Flow', () {
    testWidgets(
      'Dashboard -> Add Asset -> Assets Search & Filter -> Asset Detail -> Edit -> Archive & Delete',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            CaretendyApp(
              initialThemeMode: ThemeMode.light,
              authRepository: MockAuthRepository(
                simulatedDelay: Duration.zero,
                initialUser: const AuthUser(
                  id: 'u1',
                  name: 'Arthur Saka',
                  email: 'arthur@caretendy.app',
                ),
              ),
              assetRepository: MockAssetRepository(
                simulatedDelay: Duration.zero,
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Home Dashboard renders summary + priority action + recently accessed
          expect(find.text('Active Assets'), findsOneWidget);
          expect(find.text('Clean fan and ventilation'), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          // Tap + Add asset from Dashboard summary card
          await tester.tap(
            find.byKey(const ValueKey<String>('home-add-asset-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Add Asset'), findsOneWidget);

          // Submit empty name -> validation error
          await tester.tap(
            find.byKey(const ValueKey<String>('save-asset-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Enter an asset name.'), findsOneWidget);

          // Fill valid new asset
          await tester.enterText(
            find.byKey(const ValueKey<String>('asset-name-field')),
            'Standing Desk',
          );
          final furnitureTile = find.byKey(
            const ValueKey<String>('cat-tile-furniture'),
          );
          await tester.ensureVisible(furnitureTile);
          await tester.tap(furnitureTile);
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey<String>('save-asset-btn')),
          );
          await tester.pumpAndSettle();

          // Back on Dashboard -> Active Assets incremented to 5
          expect(find.text('5'), findsOneWidget);

          // Go to Assets tab -> search for Standing Desk
          await tester.tap(find.byKey(const ValueKey<String>('nav-assets')));
          await tester.pumpAndSettle();
          expect(find.text('5 personal items'), findsOneWidget);

          await tester.enterText(
            find.byKey(const ValueKey<String>('assets-search-field')),
            'Standing',
          );
          await tester.pumpAndSettle();
          expect(find.text('Standing Desk'), findsOneWidget);

          // Open Asset Detail
          await tester.ensureVisible(find.text('Standing Desk'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Standing Desk'));
          await tester.pumpAndSettle();
          expect(find.text('Asset Detail'), findsOneWidget);
          expect(find.text('Standing Desk'), findsOneWidget);

          // Open overflow menu -> Edit asset
          await tester.tap(
            find.byKey(const ValueKey<String>('asset-detail-overflow')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Edit asset'));
          await tester.pumpAndSettle();
          expect(find.text('Edit Asset'), findsOneWidget);

          await tester.enterText(
            find.byKey(const ValueKey<String>('asset-name-field')),
            'Standing Desk Pro',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('save-asset-btn')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Standing Desk Pro'), findsOneWidget);

          // Open overflow menu -> Delete permanently -> ConfirmDialog
          await tester.tap(
            find.byKey(const ValueKey<String>('asset-detail-overflow')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Delete permanently'));
          await tester.pumpAndSettle();
          expect(find.text('Delete permanently?'), findsOneWidget);

          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();
          expect(find.text('4 personal items'), findsOneWidget);
        } finally {
          semantics.dispose();
        }
      },
    );
  });
}
