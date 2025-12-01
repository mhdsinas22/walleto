import 'package:intl/intl.dart';

/// Date helpers shared between Firestore queries and the UI.
class AppDateUtils {
  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month);
  }

  static DateTime endOfMonth(DateTime date) {
    return DateTime(
      date.year,
      date.month + 1,
    ).subtract(const Duration(milliseconds: 1));
  }

  static String formatMonth(DateTime date) {
    return DateFormat.yMMM().format(date);
  }

  static String formatDay(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
}
