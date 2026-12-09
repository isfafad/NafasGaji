import 'package:intl/intl.dart';

/// Locale-aware date formatting helpers (Indonesian default, English switchable).
class DateFormatter {
  DateFormatter._();

  static String formatShortDate(DateTime date, String localeCode) {
    return DateFormat('dd MMM yyyy', localeCode).format(date);
  }

  static String formatFullDate(DateTime date, String localeCode) {
    return DateFormat('EEEE, dd MMMM yyyy', localeCode).format(date);
  }

  static String formatMonthYear(DateTime date, String localeCode) {
    return DateFormat('MMMM yyyy', localeCode).format(date);
  }

  static String formatShortMonthYear(DateTime date, String localeCode) {
    return DateFormat('MMM yy', localeCode).format(date);
  }

  static String formatDayShort(DateTime date, String localeCode) {
    return DateFormat('E', localeCode).format(date);
  }

  static String formatDayMonth(DateTime date, String localeCode) {
    return DateFormat('dd MMM', localeCode).format(date);
  }

  static String formatTimestamp(DateTime date, String localeCode) {
    return DateFormat('dd MMM yyyy HH:mm', localeCode).format(date);
  }

  static String formatFileDate(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  /// Strips time components to local midnight (00:00:00).
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Returns Monday 00:00:00 of the week containing [date].
  static DateTime startOfWeek(DateTime date) {
    final normalized = dateOnly(date);
    final diff = normalized.weekday - DateTime.monday;
    return normalized.subtract(Duration(days: diff));
  }

  /// Returns Sunday 23:59:59.999 of the week containing [date].
  static DateTime endOfWeek(DateTime date) {
    final start = startOfWeek(date);
    return DateTime(start.year, start.month, start.day + 6, 23, 59, 59, 999);
  }

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999);
}
