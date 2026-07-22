import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _fullDate = DateFormat('EEEE, d MMM', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _time = DateFormat.Hm('id_ID');
  static final DateFormat _dayMonthShort = DateFormat('MMM', 'id_ID');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'id_ID');

  /// Contoh: "Jumat, 10 Jul"
  static String fullDate(DateTime date) => _fullDate.format(date);

  /// Contoh: "Juli 2026"
  static String monthYear(DateTime date) => _monthYear.format(date);

  /// Contoh: "13:35"
  static String time(DateTime date) => _time.format(date);

  /// Contoh: "JUL"
  static String monthShort(DateTime date) =>
      _dayMonthShort.format(date).toUpperCase();

  static String monthKey(DateTime date) => DateFormat('yyyy-MM').format(date);

  /// Contoh: "2026-07-22"
  static String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  /// Contoh: "22 Jul 2026"
  static String shortDate(DateTime date) => _shortDate.format(date);
}
