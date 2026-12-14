import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/schedule_repository.dart';
import '../domain/maintenance_schedule.dart';

/// Centralized state controller for Maintenance Schedules & completion logs.
class SchedulesProvider extends ChangeNotifier {
  SchedulesProvider({required this.repository, DateTime? referenceDate})
    : _referenceDateOverride = referenceDate;

  final ScheduleRepository repository;
  final DateTime? _referenceDateOverride;

  List<MaintenanceSchedule> _allSchedules = const [];
  List<CompletedMaintenanceLog> _completedLogs = const [];
  ScheduleFilter _filter = ScheduleFilter.all;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  DateTime get now => _referenceDateOverride ?? DateTime.now();

  List<MaintenanceSchedule> get allSchedules => _allSchedules;
  List<CompletedMaintenanceLog> get completedLogs => _completedLogs;
  ScheduleFilter get filter => _filter;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<MaintenanceSchedule> get overdueSchedules => _sortedByDue(
    _allSchedules.where((s) => s.statusAt(now) == CareStatus.overdue),
  );

  List<MaintenanceSchedule> get todaySchedules => _sortedByDue(
    _allSchedules.where((s) => s.statusAt(now) == CareStatus.dueToday),
  );

  List<MaintenanceSchedule> get upcomingSchedules => _sortedByDue(
    _allSchedules.where((s) {
      final status = s.statusAt(now);
      return status == CareStatus.dueSoon || status == CareStatus.upcoming;
    }),
  );

  List<MaintenanceSchedule> get inactiveSchedules =>
      _sortedByDue(_allSchedules.where((s) => !s.isActive));

  bool get hasAnyForCurrentFilter {
    return switch (_filter) {
      ScheduleFilter.all =>
        overdueSchedules.isNotEmpty ||
            todaySchedules.isNotEmpty ||
            upcomingSchedules.isNotEmpty,
      ScheduleFilter.overdue => overdueSchedules.isNotEmpty,
      ScheduleFilter.today => todaySchedules.isNotEmpty,
      ScheduleFilter.upcoming => upcomingSchedules.isNotEmpty,
      ScheduleFilter.inactive => inactiveSchedules.isNotEmpty,
    };
  }

  MaintenanceSchedule? findById(String id) {
    for (final s in _allSchedules) {
      if (s.id == id) return s;
    }
    return null;
  }

  static List<MaintenanceSchedule> _sortedByDue(
    Iterable<MaintenanceSchedule> items,
  ) {
    final list = items.toList();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  void setFilter(ScheduleFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    notifyListeners();
  }

  Future<void> loadSchedules({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allSchedules = await repository.listSchedules();
      _completedLogs = await repository.listLogs();
      _hasLoaded = true;
      unawaited(CaretendyNotificationService.instance.syncSchedules(_allSchedules));
    } catch (_) {
      _errorMessage = 'Unable to load maintenance schedules. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<MaintenanceSchedule?> createSchedule(ScheduleUpsertInput input) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await repository.createSchedule(input);
      _allSchedules = [..._allSchedules, created];
      unawaited(CaretendyNotificationService.instance.syncSchedules(_allSchedules));
      return created;
    } catch (_) {
      _errorMessage = 'Unable to create schedule right now.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<MaintenanceSchedule?> updateSchedule(
    String id,
    ScheduleUpsertInput input,
  ) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repository.updateSchedule(id, input);
      _allSchedules = [
        for (final s in _allSchedules) s.id == id ? updated : s,
      ];
      unawaited(CaretendyNotificationService.instance.syncSchedules(_allSchedules));
      return updated;
    } catch (_) {
      _errorMessage = 'Unable to update schedule right now.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deactivateSchedule(String id) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await repository.deactivateSchedule(id);
      _allSchedules = [
        for (final s in _allSchedules) s.id == id ? updated : s,
      ];
      unawaited(CaretendyNotificationService.instance.syncSchedules(_allSchedules));
      return true;
    } catch (_) {
      _errorMessage = 'Unable to deactivate schedule right now.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<ScheduleCompletionResult?> completeSchedule(
    String id,
    ScheduleCompletionInput input,
  ) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.completeSchedule(id, input);
      _allSchedules = [
        for (final s in _allSchedules) s.id == id ? result.updatedSchedule : s,
      ];
      _completedLogs = [result.createdLog, ..._completedLogs];
      unawaited(CaretendyNotificationService.instance.syncSchedules(_allSchedules));
      return result;
    } catch (_) {
      _errorMessage = 'Unable to complete schedule right now.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Snoozes an active schedule forward by [days] from today or its current
  /// due date (whichever is later).
  Future<MaintenanceSchedule?> snoozeSchedule(String id, int days) async {
    final existing = findById(id);
    if (existing == null || !existing.isActive) return null;

    final baseDate = existing.dueDate.isAfter(now) ? existing.dueDate : now;
    final nextDue = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
    ).add(Duration(days: days));

    return updateSchedule(
      id,
      ScheduleUpsertInput(
        assetId: existing.assetId,
        assetName: existing.assetName,
        title: existing.title,
        dueDate: nextDue,
        description: existing.description,
        recurrenceType: existing.recurrenceType,
        recurrenceInterval: existing.recurrenceInterval,
        estimatedCost: existing.estimatedCost,
        illustration: existing.illustration,
      ),
    );
  }
}
