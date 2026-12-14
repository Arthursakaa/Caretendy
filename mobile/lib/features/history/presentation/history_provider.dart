import 'package:flutter/foundation.dart';

import '../../assets/domain/asset_item.dart';
import '../../schedules/domain/maintenance_schedule.dart';
import '../data/http_maintenance_log_repository.dart';
import '../data/maintenance_log_repository.dart';
import '../domain/maintenance_log.dart';

/// Centralized state controller for Maintenance History & Spending Insights.
class HistoryProvider extends ChangeNotifier {
  HistoryProvider({required this.repository, DateTime? referenceDate})
    : _referenceDateOverride = referenceDate;

  final MaintenanceLogRepository repository;
  final DateTime? _referenceDateOverride;

  List<MaintenanceLog> _allLogs = const [];
  String? _selectedAssetId;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  DateTime get now => _referenceDateOverride ?? DateTime.now();

  List<MaintenanceLog> get allLogs => _allLogs;
  String? get selectedAssetId => _selectedAssetId;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<MaintenanceLog> get filteredLogs {
    if (_selectedAssetId == null) return _allLogs;
    return _allLogs
        .where((log) => log.assetId == _selectedAssetId)
        .toList(growable: false);
  }

  /// Distinct `(assetId, assetName)` pairs present in recorded logs for filter chips.
  List<(String, String)> get filterableAssets {
    final seen = <String, String>{};
    for (final log in _allLogs) {
      seen.putIfAbsent(log.assetId, () => log.assetName);
    }
    return seen.entries.map((e) => (e.key, e.value)).toList(growable: false);
  }

  int get totalSpending =>
      filteredLogs.fold<int>(0, (sum, log) => sum + (log.cost ?? 0));

  int get currentMonthSpending => filteredLogs
      .where(
        (log) =>
            log.performedDate.year == now.year &&
            log.performedDate.month == now.month,
      )
      .fold<int>(0, (sum, log) => sum + (log.cost ?? 0));

  int get logCount => filteredLogs.length;

  /// Monthly spending totals for the trailing 6 months (oldest -> newest)
  /// used by the Insights bar chart.
  List<({String label, int total, bool isCurrentMonth})>
  get monthlySpendingLast6Months {
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final result = <({String label, int total, bool isCurrentMonth})>[];
    for (var offset = 5; offset >= 0; offset--) {
      final target = DateTime(now.year, now.month - offset, 1);
      final total = filteredLogs
          .where(
            (log) =>
                log.performedDate.year == target.year &&
                log.performedDate.month == target.month,
          )
          .fold<int>(0, (sum, log) => sum + (log.cost ?? 0));
      result.add((
        label: monthNames[target.month - 1],
        total: total,
        isCurrentMonth: offset == 0,
      ));
    }
    return result;
  }

  /// Spending breakdown by asset (top 4 sorted descending) for proportional bars.
  List<({String assetName, int total, double ratio})> get spendingByAsset {
    final totals = <String, int>{};
    for (final log in filteredLogs) {
      final cost = log.cost ?? 0;
      if (cost <= 0) continue;
      totals[log.assetName] = (totals[log.assetName] ?? 0) + cost;
    }
    final grandTotal = totals.values.fold<int>(0, (a, b) => a + b);
    if (grandTotal <= 0) return const [];
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .take(4)
        .map(
          (e) => (
            assetName: e.key,
            total: e.value,
            ratio: e.value / grandTotal,
          ),
        )
        .toList(growable: false);
  }

  MaintenanceLog? findById(String id) {
    for (final log in _allLogs) {
      if (log.id == id) return log;
    }
    return null;
  }

  void setSelectedAssetId(String? assetId) {
    if (_selectedAssetId == assetId) return;
    _selectedAssetId = assetId;
    notifyListeners();
  }

  Future<void> loadLogs({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allLogs = await repository.listLogs();
      _hasLoaded = true;
    } catch (_) {
      _errorMessage = 'Unable to load maintenance history. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static List<MaintenanceLog> _sortedDescending(Iterable<MaintenanceLog> logs) {
    final list = logs.toList();
    list.sort((a, b) => b.performedDate.compareTo(a.performedDate));
    return List<MaintenanceLog>.unmodifiable(list);
  }

  Future<MaintenanceLog?> createLog(MaintenanceLogInput input) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await repository.createLog(input);
      _allLogs = _sortedDescending([created, ..._allLogs]);
      return created;
    } catch (_) {
      _errorMessage = 'Unable to save maintenance log right now.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<MaintenanceLog?> updateLog(
    String id,
    MaintenanceLogInput input,
  ) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repository.updateLog(id, input);
      _allLogs = _sortedDescending([
        for (final log in _allLogs) log.id == id ? updated : log,
      ]);
      return updated;
    } catch (_) {
      _errorMessage = 'Unable to update maintenance log right now.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteLog(String id) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.deleteLog(id);
      _allLogs = _allLogs
          .where((log) => log.id != id)
          .toList(growable: false);
      return true;
    } catch (_) {
      _errorMessage = 'Unable to delete maintenance log right now.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Syncs a log produced by completing a maintenance schedule so Insights
  /// updates immediately without duplicating server-side atomic log creation.
  Future<void> recordFromScheduleCompletion(
    CompletedMaintenanceLog completed, {
    AssetIllustrationType illustration = AssetIllustrationType.none,
  }) async {
    if (repository is HttpMaintenanceLogRepository) {
      await loadLogs(force: true);
      return;
    }
    await createLog(
      MaintenanceLogInput(
        assetId: completed.assetId,
        assetName: completed.assetName,
        scheduleId: completed.scheduleId,
        title: completed.title,
        performedDate: completed.performedDate,
        cost: completed.cost,
        providerName: completed.providerName,
        notes: completed.notes,
        illustration: illustration,
      ),
    );
  }
}
