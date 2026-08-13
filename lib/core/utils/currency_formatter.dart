import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(
    double amount, {
    String symbol = 'DA',
    String position = 'after',
    int decimalDigits = 0,
  }) {
    final formatter = NumberFormat.currency(
      symbol: '',
      decimalDigits: decimalDigits,
    );
    final formatted = formatter.format(amount).trim();

    if (position == 'before') {
      return '$symbol $formatted';
    }
    return '$formatted $symbol';
  }

  static String formatCompact(double amount, {String symbol = 'DA'}) {
    final formatter = NumberFormat.compact();
    return '${formatter.format(amount)} $symbol';
  }

  static double? parse(String value) {
    try {
      final cleaned = value.replaceAll(RegExp(r'[^\d.,]'), '');
      return double.tryParse(cleaned.replaceAll(',', '.'));
    } catch (_) {
      return null;
    }
  }
}