import '../../assets/domain/asset_item.dart';
import '../domain/maintenance_schedule.dart';

/// Contract for Maintenance Schedule operations (`API_SPECIFICATION.md` §6).
abstract class ScheduleRepository {
  Future<List<MaintenanceSchedule>> listSchedules();
  Future<List<CompletedMaintenanceLog>> listLogs();
  Future<MaintenanceSchedule> createSchedule(ScheduleUpsertInput input);
  Future<MaintenanceSchedule> updateSchedule(
    String id,
    ScheduleUpsertInput input,
  );
  Future<MaintenanceSchedule> deactivateSchedule(String id);
  Future<ScheduleCompletionResult> completeSchedule(
    String id,
    ScheduleCompletionInput input,
  );
}

/// Local in-memory implementation pre-seeded with Caretendy's approved Stitch
/// schedule reference tasks (`maintenance_schedule.png`).
class MockScheduleRepository implements ScheduleRepository {
  MockScheduleRepository({
    this.simulatedDelay = const Duration(milliseconds: 200),
    DateTime? referenceDate,
    List<MaintenanceSchedule>? initialSchedules,
  }) : _referenceDate = referenceDate ?? DateTime.now(),
       _schedules = List<MaintenanceSchedule>.of(
         initialSchedules ??
             _defaultSeedSchedules(referenceDate ?? DateTime.now()),
       );

  final Duration simulatedDelay;
  final DateTime _referenceDate;
  final List<MaintenanceSchedule> _schedules;
  final List<CompletedMaintenanceLog> _logs = [];
  int _nextScheduleId = 200;
  int _nextLogId = 500;

  DateTime get referenceDate => _referenceDate;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<MaintenanceSchedule>> listSchedules() async {
    await _delay();
    return List<MaintenanceSchedule>.unmodifiable(_schedules);
  }

  @override
  Future<List<CompletedMaintenanceLog>> listLogs() async {
    await _delay();
    return List<CompletedMaintenanceLog>.unmodifiable(_logs);
  }

  @override
  Future<MaintenanceSchedule> createSchedule(ScheduleUpsertInput input) async {
    await _delay();
    final created = MaintenanceSchedule(
      id: 'sched-${_nextScheduleId++}',
      assetId: input.assetId,
      assetName: input.assetName,
      title: input.title.trim(),
      dueDate: DateTime(
        input.dueDate.year,
        input.dueDate.month,
        input.dueDate.day,
      ),
      description: _cleanOptional(input.description),
      recurrenceType: input.recurrenceType,
      recurrenceInterval: input.recurrenceInterval,
      estimatedCost: input.estimatedCost,
      illustration: input.illustration,
      isActive: true,
    );
    _schedules.insert(0, created);
    return created;
  }

  @override
  Future<MaintenanceSchedule> updateSchedule(
    String id,
    ScheduleUpsertInput input,
  ) async {
    await _delay();
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index == -1) throw StateError('Schedule not found.');
    final updated = _schedules[index].copyWith(
      assetId: input.assetId,
      assetName: input.assetName,
      title: input.title.trim(),
      dueDate: DateTime(
        input.dueDate.year,
        input.dueDate.month,
        input.dueDate.day,
      ),
      description: _cleanOptional(input.description),
      recurrenceType: input.recurrenceType,
      recurrenceInterval: input.recurrenceInterval,
      estimatedCost: input.estimatedCost,
      illustration: input.illustration,
    );
    _schedules[index] = updated;
    return updated;
  }

  @override
  Future<MaintenanceSchedule> deactivateSchedule(String id) async {
    await _delay();
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index == -1) throw StateError('Schedule not found.');
    final updated = _schedules[index].copyWith(isActive: false);
    _schedules[index] = updated;
    return updated;
  }

  @override
  Future<ScheduleCompletionResult> completeSchedule(
    String id,
    ScheduleCompletionInput input,
  ) async {
    await _delay();
    final index = _schedules.indexWhere((s) => s.id == id);
    if (index == -1) throw StateError('Schedule not found.');

    final current = _schedules[index];
    if (!current.isActive) {
      throw StateError('Schedule is already inactive.');
    }

    final createdLog = CompletedMaintenanceLog(
      id: 'log-${_nextLogId++}',
      scheduleId: current.id,
      assetId: current.assetId,
      assetName: current.assetName,
      title: current.title,
      performedDate: input.performedDate,
      cost: input.actualCost,
      providerName: _cleanOptional(input.providerName),
      notes: _cleanOptional(input.notes),
    );
    _logs.insert(0, createdLog);

    final nextDue = current.computeNextDueDate();
    final updatedSchedule = current.isRecurring && nextDue != null
        ? current.copyWith(
            dueDate: nextDue,
            lastCompletedDate: input.performedDate,
          )
        : current.copyWith(
            isActive: false,
            lastCompletedDate: input.performedDate,
          );
    _schedules[index] = updatedSchedule;

    return ScheduleCompletionResult(
      updatedSchedule: updatedSchedule,
      createdLog: createdLog,
    );
  }

  static String? _cleanOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<MaintenanceSchedule> _defaultSeedSchedules(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return <MaintenanceSchedule>[
      MaintenanceSchedule(
        id: 'sched-camera-1',
        assetId: 'asset-camera-4',
        assetName: 'Sony Alpha A6400',
        title: 'Clean camera sensor',
        description: 'Inspect sensor with loupe and use air blower.',
        dueDate: today.subtract(const Duration(days: 3)),
        recurrenceType: RecurrenceType.none,
        estimatedCost: 120000,
        illustration: AssetIllustrationType.camera,
      ),
      MaintenanceSchedule(
        id: 'sched-bike-2',
        assetId: 'asset-bike-2',
        assetName: 'Polygon Bicycle',
        title: 'Check tire pressure',
        description: 'Top up front & rear tires to 90 PSI and inspect tread.',
        dueDate: today,
        recurrenceType: RecurrenceType.weekly,
        recurrenceInterval: 2,
        illustration: AssetIllustrationType.bicycle,
      ),
      MaintenanceSchedule(
        id: 'sched-laptop-3',
        assetId: 'asset-laptop-1',
        assetName: 'ASUS Vivobook Laptop',
        title: 'Clean fan and ventilation',
        description: 'Blow out dust from intake vents and check thermal paste.',
        dueDate: today.add(const Duration(days: 4)),
        recurrenceType: RecurrenceType.monthly,
        recurrenceInterval: 6,
        estimatedCost: 150000,
        illustration: AssetIllustrationType.laptop,
      ),
      MaintenanceSchedule(
        id: 'sched-ac-4',
        assetId: 'asset-ac-3',
        assetName: 'Daikin Inverter AC',
        title: 'Filter cleaning',
        description: 'Wash mesh air filter and verify outdoor condenser flow.',
        dueDate: today.add(const Duration(days: 22)),
        recurrenceType: RecurrenceType.monthly,
        recurrenceInterval: 3,
        estimatedCost: 120000,
        illustration: AssetIllustrationType.airConditioner,
      ),
    ];
  }
}
