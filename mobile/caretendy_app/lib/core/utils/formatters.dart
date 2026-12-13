import 'package:intl/intl.dart';

/// Shared date & currency formatters aligned with Caretendy's `IDR` default.
abstract final class AppFormatters {
  static final _idrFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final _shortDateFormat = DateFormat('MMM d, yyyy');
  static final _longDateFormat = DateFormat('MMMM d, yyyy');
  static final _headerDateFormat = DateFormat('EEEE, MMMM d, yyyy');

  /// Formats an integer amount in IDR, e.g. `150000` -> `Rp150,000`.
  static String idr(num amount) => _idrFormat.format(amount);

  /// Formats a date as `Dec 18, 2026`.
  static String shortDate(DateTime date) => _shortDateFormat.format(date);

  /// Formats a date as `December 18, 2026`.
  static String longDate(DateTime date) => _longDateFormat.format(date);

  /// Formats a date as `Friday, December 11, 2026`.
  static String headerDate(DateTime date) => _headerDateFormat.format(date);

  /// Parses an ISO `YYYY-MM-DD` date string safely.
  static DateTime? tryParseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  /// Formats a [DateTime] to ISO date-only string `YYYY-MM-DD`.
  static String toIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Returns a friendly time-of-day greeting for the Home Dashboard.
  static String greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
