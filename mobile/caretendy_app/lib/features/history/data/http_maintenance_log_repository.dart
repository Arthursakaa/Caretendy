import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../assets/domain/asset_item.dart';
import '../domain/maintenance_log.dart';
import 'maintenance_log_repository.dart';

/// Live HTTP implementation of [MaintenanceLogRepository] against
/// `/api/v1/maintenance-logs`.
class HttpMaintenanceLogRepository implements MaintenanceLogRepository {
  HttpMaintenanceLogRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<MaintenanceLog>> listLogs() async {
    final json = await apiClient.get(
      '/api/v1/maintenance-logs',
      queryParameters: const {'page': '1', 'pageSize': '100'},
    ) as Map<String, dynamic>;

    final rawItems = (json['items'] as List?) ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(_logFromJson)
        .toList();
  }

  @override
  Future<MaintenanceLog> createLog(MaintenanceLogInput input) async {
    final json = await apiClient.post(
      '/api/v1/maintenance-logs',
      body: _toUpsertPayload(input),
    ) as Map<String, dynamic>;
    return _logFromJson(json);
  }

  @override
  Future<MaintenanceLog> updateLog(String id, MaintenanceLogInput input) async {
    final json = await apiClient.put(
      '/api/v1/maintenance-logs/$id',
      body: _toUpsertPayload(input),
    ) as Map<String, dynamic>;
    return _logFromJson(json);
  }

  @override
  Future<void> deleteLog(String id) async {
    await apiClient.delete('/api/v1/maintenance-logs/$id');
  }

  static Map<String, dynamic> _toUpsertPayload(MaintenanceLogInput input) {
    return {
      'assetId': input.assetId,
      'scheduleId': input.scheduleId,
      'title': input.title.trim(),
      'description': input.notes?.trim(),
      'performedDate': AppFormatters.toIsoDate(input.performedDate),
      'providerName': input.providerName?.trim(),
      'cost': input.cost,
      'currencyCode': 'IDR',
      'notes': input.notes?.trim(),
    };
  }

  static MaintenanceLog _logFromJson(Map<String, dynamic> json) {
    final assetName = (json['assetName'] as String?) ?? '';
    return MaintenanceLog(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      assetName: assetName,
      scheduleId: json['scheduleId'] as String?,
      title: json['title'] as String,
      performedDate:
          AppFormatters.tryParseIsoDate(json['performedDate'] as String?) ??
          DateTime.now(),
      cost: (json['cost'] as num?)?.round(),
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      providerName: json['providerName'] as String?,
      notes: (json['notes'] as String?) ?? (json['description'] as String?),
      illustration: _inferIllustration(assetName),
    );
  }

  static AssetIllustrationType _inferIllustration(String assetName) {
    final lower = assetName.toLowerCase();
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
    if (lower.contains('bike') || lower.contains('bicycle')) {
      return AssetIllustrationType.bicycle;
    }
    return AssetIllustrationType.none;
  }
}
