import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/asset_category.dart';
import '../domain/asset_item.dart';
import 'asset_repository.dart';

/// Live HTTP implementation of [AssetRepository] against `/api/v1/assets`
/// and `/api/v1/categories`.
class HttpAssetRepository implements AssetRepository {
  HttpAssetRepository({required this.apiClient});

  final ApiClient apiClient;

  Map<AssetCategory, String>? _categoryIdsByEnum;

  Future<Map<AssetCategory, String>> _ensureCategoryIds() async {
    if (_categoryIdsByEnum != null && _categoryIdsByEnum!.isNotEmpty) {
      return _categoryIdsByEnum!;
    }

    final raw = await apiClient.get('/api/v1/categories');
    final map = <AssetCategory, String>{};
    if (raw is List) {
      for (final entry in raw.whereType<Map<String, dynamic>>()) {
        final slug = (entry['slug'] as String?) ?? '';
        final id = entry['id'] as String?;
        if (id == null) continue;
        final mapped = _categoryFromSlug(slug);
        map.putIfAbsent(mapped, () => id);
      }
    }
    _categoryIdsByEnum = map;
    return map;
  }

  Future<String> _resolveCategoryId(AssetCategory category) async {
    final map = await _ensureCategoryIds();
    return map[category] ??
        map[AssetCategory.other] ??
        '11111111-1111-1111-1111-111111111109';
  }

  @override
  Future<List<AssetItem>> listAssets({bool includeArchived = true}) async {
    final json = await apiClient.get(
      '/api/v1/assets',
      queryParameters: {
        'includeArchived': includeArchived.toString(),
        'page': '1',
        'pageSize': '100',
      },
    ) as Map<String, dynamic>;

    final rawItems = (json['items'] as List?) ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(_assetFromSummaryJson)
        .toList();
  }

  @override
  Future<AssetItem> createAsset(AssetUpsertInput input) async {
    final categoryId = await _resolveCategoryId(input.category);
    final json = await apiClient.post(
      '/api/v1/assets',
      body: _toUpsertPayload(categoryId, input),
    ) as Map<String, dynamic>;
    return _assetFromDetailJson(json);
  }

  @override
  Future<AssetItem> updateAsset(String id, AssetUpsertInput input) async {
    final categoryId = await _resolveCategoryId(input.category);
    final json = await apiClient.put(
      '/api/v1/assets/$id',
      body: _toUpsertPayload(categoryId, input),
    ) as Map<String, dynamic>;
    return _assetFromDetailJson(json);
  }

  @override
  Future<AssetItem> setArchived(String id, {required bool archived}) async {
    final json = await apiClient.patch(
      '/api/v1/assets/$id/archive',
      body: {'isArchived': archived},
    ) as Map<String, dynamic>;
    return _assetFromDetailJson(json);
  }

  @override
  Future<void> deleteAsset(String id) async {
    await apiClient.delete('/api/v1/assets/$id');
  }

  static Map<String, dynamic> _toUpsertPayload(
    String categoryId,
    AssetUpsertInput input,
  ) {
    return {
      'categoryId': categoryId,
      'name': input.name.trim(),
      'description': input.notes?.trim(),
      'brand': input.brand?.trim(),
      'model': input.model?.trim(),
      'serialNumber': input.serialNumber?.trim(),
      'purchaseDate': input.purchaseDate != null
          ? AppFormatters.toIsoDate(input.purchaseDate!)
          : null,
      'purchasePrice': input.purchasePrice,
      'warrantyExpiryDate': input.warrantyExpiryDate != null
          ? AppFormatters.toIsoDate(input.warrantyExpiryDate!)
          : null,
      'locationNote': input.locationNote?.trim(),
      'currencyCode': 'IDR',
    };
  }

  static AssetItem _assetFromSummaryJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    final category = _categoryFromSlug((json['categorySlug'] as String?) ?? '');
    return AssetItem(
      id: json['id'] as String,
      name: name,
      category: category,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      isArchived: (json['isArchived'] as bool?) ?? false,
      illustration: _inferIllustration(name, category),
      nextSchedule: _parseNextSchedule(
        json['nextSchedule'] as Map<String, dynamic>?,
      ),
      updatedAt:
          DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  static AssetItem _assetFromDetailJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    final category = _categoryFromSlug((json['categorySlug'] as String?) ?? '');
    final rawLogs = (json['recentLogs'] as List?) ?? const [];

    return AssetItem(
      id: json['id'] as String,
      name: name,
      category: category,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      serialNumber: json['serialNumber'] as String?,
      purchaseDate: AppFormatters.tryParseIsoDate(
        json['purchaseDate'] as String?,
      ),
      purchasePrice: (json['purchasePrice'] as num?)?.round(),
      warrantyExpiryDate: AppFormatters.tryParseIsoDate(
        json['warrantyExpiryDate'] as String?,
      ),
      locationNote: json['locationNote'] as String?,
      notes: json['description'] as String?,
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      isArchived: (json['isArchived'] as bool?) ?? false,
      illustration: _inferIllustration(name, category),
      nextSchedule: _parseNextSchedule(
        json['nextSchedule'] as Map<String, dynamic>?,
      ),
      recentLogs: rawLogs
          .whereType<Map<String, dynamic>>()
          .map(
            (l) => AssetMaintenanceLogSummary(
              id: l['id'] as String,
              title: l['title'] as String,
              performedDate:
                  AppFormatters.tryParseIsoDate(
                    l['performedDate'] as String?,
                  ) ??
                  DateTime.now(),
              cost: (l['cost'] as num?)?.round() ?? 0,
              providerName: l['providerName'] as String?,
            ),
          )
          .toList(),
      updatedAt:
          DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  static AssetNextScheduleSummary? _parseNextSchedule(
    Map<String, dynamic>? json,
  ) {
    if (json == null) return null;
    final dueDate =
        AppFormatters.tryParseIsoDate(json['dueDate'] as String?) ??
        DateTime.now();
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final diff = dueDate.difference(todayDate).inDays;
    final status = diff < 0
        ? CareStatus.overdue
        : diff == 0
        ? CareStatus.dueToday
        : diff <= 7
        ? CareStatus.dueSoon
        : CareStatus.upcoming;

    final type = (json['recurrenceType'] as String?) ?? 'none';
    final interval = (json['recurrenceInterval'] as num?)?.toInt() ?? 1;
    final recurrenceLabel = type == 'none'
        ? 'One-time'
        : 'Recurring (Every $interval $type)';

    return AssetNextScheduleSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: dueDate,
      status: status,
      recurrenceLabel: recurrenceLabel,
    );
  }

  static AssetCategory _categoryFromSlug(String slug) {
    return switch (slug.toLowerCase()) {
      'electronics' => AssetCategory.electronics,
      'vehicles' || 'vehicle' => AssetCategory.vehicle,
      'home-appliances' || 'appliances' => AssetCategory.appliances,
      'furniture' => AssetCategory.furniture,
      'tools-equipment' || 'tools' => AssetCategory.tools,
      _ => AssetCategory.other,
    };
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
}
