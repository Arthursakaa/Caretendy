import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/schedules/domain/maintenance_schedule.dart';

/// Local Android notification scheduler for Caretendy maintenance reminders.
///
/// Schedules local reminders at 09:00 AM for 3 days before, 1 day before,
/// and on the due date of each active maintenance schedule. Safely no-ops in
/// tests and on non-Android platforms.
class CaretendyNotificationService {
  CaretendyNotificationService._();

  static final CaretendyNotificationService instance =
      CaretendyNotificationService._();

  static const _channelId = 'caretendy_care_reminders';
  static const _channelName = 'Care Reminders';
  static const _channelDescription =
      'Upcoming and due-today maintenance reminders for your personal assets.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _enabled = true;

  bool get isEnabled => _enabled;

  bool get _isSupportedPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize({bool enabled = true}) async {
    _enabled = enabled;
    if (_initialized || !_isSupportedPlatform) return;

    try {
      tz_data.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in widget tests or headless environments.
    }
  }

  Future<bool> requestPermission() async {
    if (!_isSupportedPlatform) return false;
    try {
      await initialize(enabled: _enabled);
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(
    bool enabled, {
    List<MaintenanceSchedule> schedules = const [],
  }) async {
    _enabled = enabled;
    if (!_isSupportedPlatform) return;
    if (!enabled) {
      await cancelAll();
      return;
    }
    await requestPermission();
    await syncSchedules(schedules);
  }

  Future<void> cancelAll() async {
    if (!_isSupportedPlatform) return;
    try {
      await initialize(enabled: _enabled);
      await _plugin.cancelAll();
    } catch (_) {
      // Safe no-op.
    }
  }

  /// Replaces all scheduled Caretendy reminders to match [schedules].
  Future<void> syncSchedules(List<MaintenanceSchedule> schedules) async {
    if (!_isSupportedPlatform) return;
    try {
      await initialize(enabled: _enabled);
      await _plugin.cancelAll();
      if (!_enabled) return;

      final now = tz.TZDateTime.now(tz.local);
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const details = NotificationDetails(android: androidDetails);

      final active = schedules.where((s) => s.isActive).take(18);
      for (final schedule in active) {
        final baseId = (schedule.id.hashCode.abs() % 90000) * 10;
        final offsets = <(int daysBefore, String prefix)>[
          (3, 'In 3 days'),
          (1, 'Tomorrow'),
          (0, 'Due today'),
        ];

        for (var i = 0; i < offsets.length; i++) {
          final (daysBefore, prefix) = offsets[i];
          final targetDay = schedule.dueDate.subtract(
            Duration(days: daysBefore),
          );
          final scheduledDate = tz.TZDateTime(
            tz.local,
            targetDay.year,
            targetDay.month,
            targetDay.day,
            9,
            0,
          );
          if (!scheduledDate.isAfter(now)) continue;

          await _plugin.zonedSchedule(
            id: baseId + i,
            title: '$prefix: ${schedule.title}',
            body: '${schedule.assetName} — keep it in great shape.',
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (_) {
      // Never crash app flow if OS denies or plugin is unavailable in tests.
    }
  }
}
