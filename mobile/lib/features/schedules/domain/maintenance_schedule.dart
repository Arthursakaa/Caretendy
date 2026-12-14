import 'package:flutter/foundation.dart';

import '../../../core/widgets/status_badge.dart';
import '../../assets/domain/asset_item.dart';

/// Recurrence modes aligned with `API_SPECIFICATION.md` §6 & `TECHNICAL_ARCHITECTURE.md` §8.
enum RecurrenceType {
  none('One-time'),
  weekly('Weekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const RecurrenceType(this.label);
  final String label;
}

/// Filter tabs for the Schedule screen (`UX_FLOW.md` §6).
enum ScheduleFilter {
  all('All'),
  overdue('Overdue'),
  today('Today'),
  upcoming('Upcoming'),
  inactive('Inactive');

  const ScheduleFilter(this.label);
  final String label;
}

/// Maintenance schedule domain model aligned with `API_SPECIFICATION.md` §6.
@immutable
class MaintenanceSchedule {
  const MaintenanceSchedule({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.title,
    required this.dueDate,
    this.description,
    this.recurrenceType = RecurrenceType.none,
    this.recurrenceInterval = 1,
    this.estimatedCost,
    this.currencyCode = 'IDR',
    this.isActive = true,
    this.illustration = AssetIllustrationType.none,
    this.lastCompletedDate,
  });

  final String id;
  final String assetId;
  final String assetName;
  final String title;
  final DateTime dueDate;
  final String? description;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final int? estimatedCost;
  final String currencyCode;
  final bool isActive;
  final AssetIllustrationType illustration;
  final DateTime? lastCompletedDate;

  bool get isRecurring => recurrenceType != RecurrenceType.none;

  String get recurrenceSummary {
    if (!isRecurring) return 'One-time';
    final unit = switch (recurrenceType) {
      RecurrenceType.none => '',
      RecurrenceType.weekly => recurrenceInterval == 1 ? 'week' : 'weeks',
      RecurrenceType.monthly => recurrenceInterval == 1 ? 'month' : 'months',
      RecurrenceType.yearly => recurrenceInterval == 1 ? 'year' : 'years',
    };
    return recurrenceInterval == 1
        ? 'Every $unit'
        : 'Every $recurrenceInterval $unit';
  }

  /// Derives semantic [CareStatus] relative to [referenceDate] (date-only).
  CareStatus statusAt(DateTime referenceDate) {
    if (!isActive) return CareStatus.inactive;
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diffDays = due.difference(today).inDays;
    if (diffDays < 0) return CareStatus.overdue;
    if (diffDays == 0) return CareStatus.dueToday;
    if (diffDays <= 7) return CareStatus.dueSoon;
    return CareStatus.upcoming;
  }

  /// Calculates the next due date for recurring schedules with month-end and
  /// leap-day clamping (`TECHNICAL_ARCHITECTURE.md` §8).
  DateTime? computeNextDueDate() {
    if (!isRecurring) return null;
    final step = recurrenceInterval < 1 ? 1 : recurrenceInterval;
    return switch (recurrenceType) {
      RecurrenceType.none => null,
      RecurrenceType.weekly => dueDate.add(Duration(days: 7 * step)),
      RecurrenceType.monthly => _addMonthsClamped(dueDate, step),
      RecurrenceType.yearly => _addMonthsClamped(dueDate, 12 * step),
    };
  }

  static DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > lastDayOfTargetMonth
        ? lastDayOfTargetMonth
        : date.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  MaintenanceSchedule copyWith({
    String? id,
    String? assetId,
    String? assetName,
    String? title,
    DateTime? dueDate,
    String? description,
    RecurrenceType? recurrenceType,
    int? recurrenceInterval,
    int? estimatedCost,
    String? currencyCode,
    bool? isActive,
    AssetIllustrationType? illustration,
    DateTime? lastCompletedDate,
  }) {
    return MaintenanceSchedule(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      assetName: assetName ?? this.assetName,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      description: description ?? this.description,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      currencyCode: currencyCode ?? this.currencyCode,
      isActive: isActive ?? this.isActive,
      illustration: illustration ?? this.illustration,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}

/// Request payload for creating or updating a [MaintenanceSchedule].
@immutable
class ScheduleUpsertInput {
  const ScheduleUpsertInput({
    required this.assetId,
    required this.assetName,
    required this.title,
    required this.dueDate,
    this.description,
    this.recurrenceType = RecurrenceType.none,
    this.recurrenceInterval = 1,
    this.estimatedCost,
    this.illustration = AssetIllustrationType.none,
  });

  final String assetId;
  final String assetName;
  final String title;
  final DateTime dueDate;
  final String? description;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final int? estimatedCost;
  final AssetIllustrationType illustration;
}

/// Request payload for completing a schedule (`API_SPECIFICATION.md` §6).
@immutable
class ScheduleCompletionInput {
  const ScheduleCompletionInput({
    required this.performedDate,
    this.actualCost,
    this.providerName,
    this.notes,
  });

  final DateTime performedDate;
  final int? actualCost;
  final String? providerName;
  final String? notes;
}

/// Maintenance log record produced when completing a schedule.
@immutable
class CompletedMaintenanceLog {
  const CompletedMaintenanceLog({
    required this.id,
    required this.scheduleId,
    required this.assetId,
    required this.assetName,
    required this.title,
    required this.performedDate,
    this.cost,
    this.providerName,
    this.notes,
  });

  final String id;
  final String? scheduleId;
  final String assetId;
  final String assetName;
  final String title;
  final DateTime performedDate;
  final int? cost;
  final String? providerName;
  final String? notes;
}

/// Atomic result of completing a maintenance schedule.
@immutable
class ScheduleCompletionResult {
  const ScheduleCompletionResult({
    required this.updatedSchedule,
    required this.createdLog,
  });

  final MaintenanceSchedule updatedSchedule;
  final CompletedMaintenanceLog createdLog;
}
