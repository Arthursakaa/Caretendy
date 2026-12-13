import '../../assets/domain/asset_item.dart';
import '../domain/maintenance_log.dart';

/// Contract for Maintenance Log operations (`API_SPECIFICATION.md` §7).
abstract class MaintenanceLogRepository {
  Future<List<MaintenanceLog>> listLogs();
  Future<MaintenanceLog> createLog(MaintenanceLogInput input);
  Future<MaintenanceLog> updateLog(String id, MaintenanceLogInput input);
  Future<void> deleteLog(String id);
}

/// Local in-memory implementation pre-seeded with Caretendy's reference logs.
class MockMaintenanceLogRepository implements MaintenanceLogRepository {
  MockMaintenanceLogRepository({
    this.simulatedDelay = const Duration(milliseconds: 200),
    List<MaintenanceLog>? initialLogs,
  }) : _logs = List<MaintenanceLog>.of(initialLogs ?? _defaultSeedLogs());

  final Duration simulatedDelay;
  final List<MaintenanceLog> _logs;
  int _nextId = 300;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<MaintenanceLog>> listLogs() async {
    await _delay();
    final sorted = List<MaintenanceLog>.of(_logs)
      ..sort((a, b) => b.performedDate.compareTo(a.performedDate));
    return List<MaintenanceLog>.unmodifiable(sorted);
  }

  @override
  Future<MaintenanceLog> createLog(MaintenanceLogInput input) async {
    await _delay();
    final created = MaintenanceLog(
      id: 'log-${_nextId++}',
      assetId: input.assetId,
      assetName: input.assetName,
      scheduleId: input.scheduleId,
      title: input.title.trim(),
      performedDate: DateTime(
        input.performedDate.year,
        input.performedDate.month,
        input.performedDate.day,
      ),
      cost: input.cost,
      providerName: _cleanOptional(input.providerName),
      notes: _cleanOptional(input.notes),
      illustration: input.illustration,
    );
    _logs.insert(0, created);
    return created;
  }

  @override
  Future<MaintenanceLog> updateLog(String id, MaintenanceLogInput input) async {
    await _delay();
    final index = _logs.indexWhere((e) => e.id == id);
    if (index == -1) throw StateError('Maintenance log not found.');
    final updated = _logs[index].copyWith(
      assetId: input.assetId,
      assetName: input.assetName,
      title: input.title.trim(),
      performedDate: DateTime(
        input.performedDate.year,
        input.performedDate.month,
        input.performedDate.day,
      ),
      cost: input.cost,
      providerName: _cleanOptional(input.providerName),
      notes: _cleanOptional(input.notes),
      illustration: input.illustration,
    );
    _logs[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteLog(String id) async {
    await _delay();
    _logs.removeWhere((e) => e.id == id);
  }

  static String? _cleanOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<MaintenanceLog> _defaultSeedLogs() => <MaintenanceLog>[
    MaintenanceLog(
      id: 'log-seed-1',
      assetId: 'asset-bike-2',
      assetName: 'Polygon Bicycle',
      scheduleId: 'sched-bike-2',
      title: 'Brake pad & chain tune-up',
      performedDate: DateTime(2026, 12, 6),
      cost: 85000,
      providerName: 'Local Bike Workshop',
      notes: 'Replaced rear brake pads and lubricated drivetrain.',
      illustration: AssetIllustrationType.bicycle,
    ),
    MaintenanceLog(
      id: 'log-seed-2',
      assetId: 'asset-ac-3',
      assetName: 'Daikin Inverter AC',
      scheduleId: 'sched-ac-4',
      title: 'Deep coil & filter wash',
      performedDate: DateTime(2026, 10, 5),
      cost: 120000,
      providerName: 'CoolAir Technician',
      notes: 'Cleaned indoor evaporator coil and checked freon pressure.',
      illustration: AssetIllustrationType.airConditioner,
    ),
    MaintenanceLog(
      id: 'log-seed-3',
      assetId: 'asset-laptop-1',
      assetName: 'ASUS Vivobook Laptop',
      scheduleId: 'sched-laptop-3',
      title: 'Routine fan & vent cleaning',
      performedDate: DateTime(2026, 6, 18),
      cost: 150000,
      providerName: 'ASUS Service Center',
      notes: 'Cleared intake dust and verified normal thermal readings.',
      illustration: AssetIllustrationType.laptop,
    ),
  ];
}
