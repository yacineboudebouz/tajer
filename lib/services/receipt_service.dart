import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models/app_settings.dart';
import '../data/models/sale.dart';
import '../data/models/sale_item.dart';

/// Localized labels used by the generated receipt.
class ReceiptLabels {
  final String saleTitle;
  final String total;
  final String received;
  final String change;
  final String other;

  const ReceiptLabels({
    required this.saleTitle,
    required this.total,
    required this.received,
    required this.change,
    required this.other,
  });
}

/// Builds a thermal-style PDF receipt (80mm roll, height fits the content)
/// from a completed [Sale] and the shop information in [AppSettings].
///
/// Uses Cairo for Arabic receipts and Proza Libre for Latin receipts.
class ReceiptService {
  static pw.Font? _latinBaseFont;
  static pw.Font? _latinBoldFont;
  static pw.Font? _arabicBaseFont;
  static pw.Font? _arabicBoldFont;

  Future<String> generateReceipt(
    Sale sale,
    AppSettings settings,
    ReceiptLabels labels, {
    bool isRtl = false,
  }) async {
    final fonts = await _loadFonts(isRtl: isRtl);
    final currency = settings.currencySymbol;
    String money(double v) => '$currency ${v.toStringAsFixed(2)}';
    final date = DateFormat('yyyy-MM-dd HH:mm').format(sale.createdAt);
    final header = settings.shopName.isNotEmpty ? settings.shopName : 'Tajer';
    final saleLine = '${labels.saleTitle} #${sale.saleNumber}';
    final regularItems = sale.items.where((item) => !item.isOtherAmount);
    final otherItems = sale.items.where((item) => item.isOtherAmount).toList();

    final theme = pw.ThemeData.withFont(base: fonts.base, bold: fonts.bold);
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        theme: theme,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                header,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            if (settings.shopAddress.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  settings.shopAddress,
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            if (settings.shopPhone.isNotEmpty)
              pw.Center(
                child: pw.Text(
                  settings.shopPhone,
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.Text(saleLine, style: const pw.TextStyle(fontSize: 10)),
            pw.Text(date, style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 6),
            pw.Divider(),
            ...regularItems.map((item) => _itemRow(item, money)),
            if (otherItems.isNotEmpty)
              _otherItemRow(otherItems, labels.other, money),
            pw.Divider(),
            _totalRow(labels.total, money(sale.totalAmount), bold: true),
            _totalRow(labels.received, money(sale.receivedAmount)),
            _totalRow(labels.change, money(sale.changeAmount)),
            if (settings.receiptFooter.isNotEmpty) ...[
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  settings.receiptFooter,
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final path = join(dir.path, 'receipt_${sale.saleNumber}.pdf');
    await File(path).writeAsBytes(bytes);
    return path;
  }

  Future<({pw.Font base, pw.Font bold})> _loadFonts({
    required bool isRtl,
  }) async {
    if (isRtl) {
      _arabicBaseFont ??= pw.Font.ttf(
        await rootBundle.load('assets/fonts/Cairo/static/Cairo-Regular.ttf'),
      );
      _arabicBoldFont ??= pw.Font.ttf(
        await rootBundle.load('assets/fonts/Cairo/static/Cairo-Bold.ttf'),
      );
      return (base: _arabicBaseFont!, bold: _arabicBoldFont!);
    }

    _latinBaseFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/Proza_Libre/ProzaLibre-Regular.ttf'),
    );
    _latinBoldFont ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/Proza_Libre/ProzaLibre-Bold.ttf'),
    );
    return (base: _latinBaseFont!, bold: _latinBoldFont!);
  }

  pw.Widget _itemRow(SaleItem item, String Function(double) money) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '${item.productName}  x${item.quantity}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                money(item.unitPrice),
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
              ),
              pw.Text(
                money(item.subtotal),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _otherItemRow(
    List<SaleItem> items,
    String label,
    String Function(double) money,
  ) {
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final equation = items.map((item) => money(item.unitPrice)).join(' + ');
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
              pw.Text(money(total), style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Text(
            equation,
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  pw.Widget _totalRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: 10,
      fontWeight: bold ? pw.FontWeight.bold : null,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: style),
          pw.Text(value, style: style),
        ],
      ),
    );
  }
}
