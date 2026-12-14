import '../../../core/widgets/status_badge.dart';
import '../domain/asset_category.dart';
import '../domain/asset_item.dart';

/// Contract for Asset CRUD operations (`API_SPECIFICATION.md` §5).
abstract class AssetRepository {
  Future<List<AssetItem>> listAssets({bool includeArchived = true});
  Future<AssetItem> createAsset(AssetUpsertInput input);
  Future<AssetItem> updateAsset(String id, AssetUpsertInput input);
  Future<AssetItem> setArchived(String id, {required bool archived});
  Future<void> deleteAsset(String id);
}

/// Local in-memory repository pre-seeded with Caretendy's approved Stitch
/// reference items for Milestone 6 UI verification.
class MockAssetRepository implements AssetRepository {
  MockAssetRepository({
    this.simulatedDelay = const Duration(milliseconds: 200),
    List<AssetItem>? initialItems,
  }) : _items = List<AssetItem>.of(initialItems ?? _defaultSeedItems());

  final Duration simulatedDelay;
  final List<AssetItem> _items;
  int _nextId = 100;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<AssetItem>> listAssets({bool includeArchived = true}) async {
    await _delay();
    final filtered = includeArchived
        ? _items
        : _items.where((item) => !item.isArchived);
    return List<AssetItem>.unmodifiable(filtered);
  }

  @override
  Future<AssetItem> createAsset(AssetUpsertInput input) async {
    await _delay();
    final now = DateTime.now();
    final created = AssetItem(
      id: 'asset-${_nextId++}',
      name: input.name.trim(),
      category: input.category,
      brand: _cleanOptional(input.brand),
      model: _cleanOptional(input.model),
      serialNumber: _cleanOptional(input.serialNumber),
      purchaseDate: input.purchaseDate,
      purchasePrice: input.purchasePrice,
      warrantyExpiryDate: input.warrantyExpiryDate,
      locationNote: _cleanOptional(input.locationNote),
      notes: _cleanOptional(input.notes),
      illustration: _inferIllustration(input.name, input.category),
      updatedAt: now,
    );
    _items.insert(0, created);
    return created;
  }

  @override
  Future<AssetItem> updateAsset(String id, AssetUpsertInput input) async {
    await _delay();
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw StateError('Asset not found.');
    }
    final existing = _items[index];
    final updated = existing.copyWith(
      name: input.name.trim(),
      category: input.category,
      brand: _cleanOptional(input.brand),
      model: _cleanOptional(input.model),
      serialNumber: _cleanOptional(input.serialNumber),
      purchaseDate: input.purchaseDate,
      purchasePrice: input.purchasePrice,
      warrantyExpiryDate: input.warrantyExpiryDate,
      locationNote: _cleanOptional(input.locationNote),
      notes: _cleanOptional(input.notes),
      updatedAt: DateTime.now(),
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<AssetItem> setArchived(String id, {required bool archived}) async {
    await _delay();
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw StateError('Asset not found.');
    }
    final updated = _items[index].copyWith(
      isArchived: archived,
      updatedAt: DateTime.now(),
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteAsset(String id) async {
    await _delay();
    _items.removeWhere((e) => e.id == id);
  }

  static String? _cleanOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static AssetIllustrationType _inferIllustration(
    String name,
    AssetCategory category,
  ) {
    final lower = name.toLowerCase();
    if (lower.contains('laptop') ||
        lower.contains('macbook') ||
        lower.contains('vivobook')) {
      return AssetIllustrationType.laptop;
    }
    if (lower.contains('camera') || lower.contains('sony')) {
      return AssetIllustrationType.camera;
    }
    if (lower.contains('ac') || lower.contains('air conditioner')) {
      return AssetIllustrationType.airConditioner;
    }
    if (lower.contains('bike') ||
        lower.contains('bicycle') ||
        category == AssetCategory.vehicle) {
      return AssetIllustrationType.bicycle;
    }
    return AssetIllustrationType.none;
  }

  static List<AssetItem> _defaultSeedItems() => <AssetItem>[
    AssetItem(
      id: 'asset-laptop-1',
      name: 'ASUS Vivobook Laptop',
      category: AssetCategory.electronics,
      brand: 'ASUS',
      model: 'Vivobook 14 OLED',
      purchaseDate: DateTime(2025, 3, 15),
      purchasePrice: 12500000,
      warrantyExpiryDate: DateTime(2027, 3, 15),
      notes: 'Primary work laptop, keep vents dust-free.',
      illustration: AssetIllustrationType.laptop,
      nextSchedule: AssetNextScheduleSummary(
        id: 'sched-1',
        title: 'Clean fan and ventilation',
        dueDate: DateTime(2026, 12, 18),
        status: CareStatus.dueSoon,
        recurrenceLabel: 'Recurring (Every 6 months)',
      ),
      recentLogs: [
        AssetMaintenanceLogSummary(
          id: 'log-1',
          title: 'Routine cleaning',
          performedDate: DateTime(2026, 6, 18),
          cost: 150000,
          providerName: 'ASUS Service Center',
        ),
      ],
      updatedAt: DateTime(2026, 12, 12),
    ),
    AssetItem(
      id: 'asset-bike-2',
      name: 'Polygon Bicycle',
      category: AssetCategory.vehicle,
      brand: 'Polygon',
      model: 'Strattos S4',
      purchaseDate: DateTime(2024, 9, 10),
      purchasePrice: 9800000,
      notes: 'Weekend road bike. Check tire pressure before rides.',
      illustration: AssetIllustrationType.bicycle,
      nextSchedule: AssetNextScheduleSummary(
        id: 'sched-2',
        title: 'Chain lubrication & brake check',
        dueDate: DateTime(2026, 12, 22),
        status: CareStatus.dueSoon,
        recurrenceLabel: 'Recurring (Every 2 months)',
      ),
      recentLogs: [
        AssetMaintenanceLogSummary(
          id: 'log-2',
          title: 'Brake pad & chain tune-up',
          performedDate: DateTime(2026, 10, 20),
          cost: 85000,
          providerName: 'Local Bike Workshop',
        ),
      ],
      updatedAt: DateTime(2026, 12, 11),
    ),
    AssetItem(
      id: 'asset-ac-3',
      name: 'Daikin Inverter AC',
      category: AssetCategory.appliances,
      brand: 'Daikin',
      model: 'FTKQ25UVM4',
      purchaseDate: DateTime(2024, 5, 2),
      purchasePrice: 6400000,
      notes: 'Living room unit. Wash mesh filter monthly.',
      illustration: AssetIllustrationType.airConditioner,
      nextSchedule: AssetNextScheduleSummary(
        id: 'sched-3',
        title: 'Filter cleaning',
        dueDate: DateTime(2027, 1, 5),
        status: CareStatus.upcoming,
        recurrenceLabel: 'Recurring (Every 3 months)',
      ),
      recentLogs: [
        AssetMaintenanceLogSummary(
          id: 'log-3',
          title: 'Deep coil & filter wash',
          performedDate: DateTime(2026, 10, 5),
          cost: 120000,
        ),
      ],
      updatedAt: DateTime(2026, 12, 10),
    ),
    AssetItem(
      id: 'asset-camera-4',
      name: 'Sony Alpha A6400',
      category: AssetCategory.electronics,
      brand: 'Sony',
      model: 'ILCE-6400',
      purchaseDate: DateTime(2025, 1, 20),
      purchasePrice: 13900000,
      notes: 'Store in dry cabinet at 45% RH.',
      illustration: AssetIllustrationType.camera,
      updatedAt: DateTime(2026, 12, 9),
    ),
  ];
}
