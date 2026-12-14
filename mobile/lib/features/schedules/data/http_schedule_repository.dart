import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../assets/domain/asset_item.dart';
import '../domain/maintenance_schedule.dart';
import 'schedule_repository.dart';

/// Live HTTP implementation of [ScheduleRepository] against `/api/v1/schedules`.
class HttpScheduleRepository implements ScheduleRepository {
  HttpScheduleRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<MaintenanceSchedule>> listSchedules() async {
    final responses = await Future.wait([
      apiClient.get(
        '/api/v1/schedules',
        queryParameters: const {
          'status': 'all',
          'page': '1',
          'pageSize': '100',
        },
      ),
      apiClient.get(
        '/api/v1/schedules',
        queryParameters: const {
          'status': 'inactive',
          'page': '1',
          'pageSize': '100',
        },
      ),
    ]);

    final activeResp = responses[0] as Map<String, dynamic>;
    final inactiveResp = responses[1] as Map<String, dynamic>;

    final activeItems = ((activeResp['items'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_scheduleFromJson);
    final inactiveItems = ((inactiveResp['items'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_scheduleFromJson);

    return [...activeItems, ...inactiveItems];
  }

  @override
  Future<List<CompletedMaintenanceLog>> listLogs() async {
    return const [];
  }

  @override
  Future<MaintenanceSchedule> createSchedule(ScheduleUpsertInput input) async {
    final json = await apiClient.post(
      '/api/v1/schedules',
      body: _toUpsertPayload(input),
    ) as Map<String, dynamic>;
    return _scheduleFromJson(json);
  }

  @override
  Future<MaintenanceSchedule> updateSchedule(
    String id,
    ScheduleUpsertInput input,
  ) async {
    final json = await apiClient.put(
      '/api/v1/schedules/$id',
      body: _toUpsertPayload(input),
    ) as Map<String, dynamic>;
    return _scheduleFromJson(json);
  }

  @override
  Future<MaintenanceSchedule> deactivateSchedule(String id) async {
    final json = await apiClient.patch(
      '/api/v1/schedules/$id/deactivate',
    ) as Map<String, dynamic>;
    return _scheduleFromJson(json);
  }

  @override
  Future<ScheduleCompletionResult> completeSchedule(
    String id,
    ScheduleCompletionInput input,
  ) async {
    final json = await apiClient.post(
      '/api/v1/schedules/$id/complete',
      body: {
        'performedDate': AppFormatters.toIsoDate(input.performedDate),
        'cost': input.actualCost,
        'currencyCode': 'IDR',
        'providerName': input.providerName?.trim(),
        'notes': input.notes?.trim(),
      },
    ) as Map<String, dynamic>;

    final scheduleJson = json['schedule'] as Map<String, dynamic>;
    final logJson = json['createdLog'] as Map<String, dynamic>;

    return ScheduleCompletionResult(
      updatedSchedule: _scheduleFromJson(scheduleJson),
      createdLog: CompletedMaintenanceLog(
        id: logJson['id'] as String,
        scheduleId: logJson['scheduleId'] as String?,
        assetId: logJson['assetId'] as String,
        assetName: (logJson['assetName'] as String?) ?? '',
        title: logJson['title'] as String,
        performedDate:
            AppFormatters.tryParseIsoDate(
              logJson['performedDate'] as String?,
            ) ??
            input.performedDate,
        cost: (logJson['cost'] as num?)?.round(),
        providerName: logJson['providerName'] as String?,
        notes: logJson['notes'] as String?,
      ),
    );
  }

  static Map<String, dynamic> _toUpsertPayload(ScheduleUpsertInput input) {
    return {
      'assetId': input.assetId,
      'title': input.title.trim(),
      'description': input.description?.trim(),
      'dueDate': AppFormatters.toIsoDate(input.dueDate),
      'recurrenceType': input.recurrenceType.name,
      'recurrenceInterval': input.recurrenceInterval,
      'estimatedCost': input.estimatedCost,
      'currencyCode': 'IDR',
    };
  }

  static MaintenanceSchedule _scheduleFromJson(Map<String, dynamic> json) {
    final assetName = (json['assetName'] as String?) ?? '';
    return MaintenanceSchedule(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      assetName: assetName,
      title: json['title'] as String,
      description: json['description'] as String?,
      dueDate:
          AppFormatters.tryParseIsoDate(json['dueDate'] as String?) ??
          DateTime.now(),
      recurrenceType: _parseRecurrenceType(
        (json['recurrenceType'] as String?) ?? 'none',
      ),
      recurrenceInterval: (json['recurrenceInterval'] as num?)?.toInt() ?? 1,
      estimatedCost: (json['estimatedCost'] as num?)?.round(),
      currencyCode: (json['currencyCode'] as String?) ?? 'IDR',
      isActive: (json['isActive'] as bool?) ?? true,
      illustration: _inferIllustration(assetName),
      lastCompletedDate: DateTime.tryParse(
        (json['completedAt'] as String?) ?? '',
      ),
    );
  }

  static RecurrenceType _parseRecurrenceType(String raw) {
    return switch (raw.toLowerCase()) {
      'weekly' => RecurrenceType.weekly,
      'monthly' => RecurrenceType.monthly,
      'yearly' => RecurrenceType.yearly,
      _ => RecurrenceType.none,
    };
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
