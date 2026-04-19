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
    return DateFormat('dd-MMMM-yyyy').format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static DateTime parseDateFlexible(String dateStr) {
    try {
      return DateFormat('dd-MMMM-yyyy').parse(dateStr);
    } catch (_) {}
    try {
      return DateFormat('dd MMM yyyy').parse(dateStr);
    } catch (_) {}
    return DateTime.tryParse(dateStr) ?? DateTime.now();
  }

  static String formatForEdit(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('dd-MMMM-yyyy').format(dt);
    } catch (_) {}
    try {
      DateTime dt = DateFormat('dd MMM yyyy').parse(dateStr);
      return DateFormat('dd-MMMM-yyyy').format(dt);
    } catch (_) {}
    return dateStr;
  }

}
