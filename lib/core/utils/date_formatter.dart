import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date, {String locale = 'en'}) {
    return DateFormat.yMMMd(locale).format(date);
  }

  static String formatTime(DateTime date, {String locale = 'en'}) {
    return DateFormat.jm(locale).format(date);
  }

  static String formatDateTime(DateTime date, {String locale = 'en'}) {
    return DateFormat.yMMMd(locale).add_jm().format(date);
  }

  static String formatDateShort(DateTime date, {String locale = 'en'}) {
    return DateFormat.MMMd(locale).format(date);
  }

  static String formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return formatDate(date);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  static String formatInvoiceDate(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }
}