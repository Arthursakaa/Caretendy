import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/schedules/domain/maintenance_schedule.dart';
import '../services/notification_service.dart';
import '../utils/formatters.dart';

/// Persisted user preferences for currency display and local care reminders.
class PreferencesProvider extends ChangeNotifier {
  PreferencesProvider({
    FlutterSecureStorage? storage,
    String initialCurrency = 'IDR',
    bool initialNotificationsEnabled = true,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _currencyCode = initialCurrency,
       _notificationsEnabled = initialNotificationsEnabled {
    AppFormatters.activeCurrencyCode = _currencyCode;
  }

  static const _currencyKey = 'caretendy_pref_currency';
  static const _notificationsKey = 'caretendy_pref_notifications';

  static const supportedCurrencies = <({String code, String label})>[
    (code: 'IDR', label: 'Indonesian Rupiah (Rp)'),
    (code: 'USD', label: 'US Dollar (\$)'),
    (code: 'SGD', label: 'Singapore Dollar (S\$)'),
    (code: 'MYR', label: 'Malaysian Ringgit (RM)'),
    (code: 'EUR', label: 'Euro (€)'),
  ];

  final FlutterSecureStorage _storage;
  String _currencyCode;
  bool _notificationsEnabled;

  String get currencyCode => _currencyCode;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> load() async {
    try {
      final savedCurrency = await _storage.read(key: _currencyKey);
      if (savedCurrency != null &&
          supportedCurrencies.any((c) => c.code == savedCurrency)) {
        _currencyCode = savedCurrency;
        AppFormatters.activeCurrencyCode = savedCurrency;
      }

      final savedNotif = await _storage.read(key: _notificationsKey);
      if (savedNotif != null) {
        _notificationsEnabled = savedNotif == 'true';
      }
      await CaretendyNotificationService.instance.initialize(
        enabled: _notificationsEnabled,
      );
      notifyListeners();
    } catch (_) {
      // Safe fallback in test environments.
    }
  }

  Future<void> setCurrencyCode(String code) async {
    if (_currencyCode == code) return;
    _currencyCode = code;
    AppFormatters.activeCurrencyCode = code;
    notifyListeners();
    try {
      await _storage.write(key: _currencyKey, value: code);
    } catch (_) {}
  }

  Future<void> setNotificationsEnabled(
    bool enabled, {
    List<MaintenanceSchedule> schedules = const [],
  }) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    notifyListeners();
    try {
      await _storage.write(key: _notificationsKey, value: enabled.toString());
    } catch (_) {}
    await CaretendyNotificationService.instance.setEnabled(
      enabled,
      schedules: schedules,
    );
  }
}
