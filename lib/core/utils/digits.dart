/// Arabic-Indic digits (`٠١٢٣٤٥٦٧٨٩`) versus the Latin digits the prices use.
///
/// `DateFormat` with an `ar` locale emits Arabic-Indic digits while
/// `NumberFormat` for money emits Latin ones, so one statistics card could
/// show "٢٠ أغسطس ٢٠٢٦" next to "DA 0". Everything user-facing is rendered in
/// Latin digits to match the prices.
abstract final class Digits {
  static const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  static const _extendedArabicIndic = '۰۱۲۳۴۵۶۷۸۹';

  static String toLatin(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final arabicIndex = _arabicIndic.indexOf(char);
      if (arabicIndex != -1) {
        buffer.write(arabicIndex);
        continue;
      }
      final extendedIndex = _extendedArabicIndic.indexOf(char);
      if (extendedIndex != -1) {
        buffer.write(extendedIndex);
        continue;
      }
      buffer.write(char);
    }
    return buffer.toString();
  }
}
