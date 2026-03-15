import 'package:intl/intl.dart';

class DateConverter {
  static String formatDateTime(
    DateTime dateTime, {
    String format = 'yyyy-MM-dd HH:mm:ss',
  }) {
    return DateFormat(format).format(dateTime);
  }

  static DateTime parseDateTime(
    String dateTimeString, {
    String format = 'yyyy-MM-dd HH:mm:ss',
  }) {
    return DateFormat(format).parse(dateTimeString);
  }

  static String toIso8601String(DateTime dateTime) {
    return dateTime.toIso8601String();
  }

  static DateTime fromIso8601String(String isoString) {
    return DateTime.parse(isoString);
  }

  static String formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }
}
