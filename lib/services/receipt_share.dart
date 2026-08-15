import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/models/sale.dart';
import '../l10n/app_localizations.dart';
import '../providers/settings_provider.dart';
import 'receipt_service.dart';

/// Generates a PDF receipt for [sale] using the current shop settings and
/// shares it (e.g. via WhatsApp). Shows a snackbar with the result.
Future<void> shareReceipt(BuildContext context, Sale sale) async {
  final l10n = AppLocalizations.of(context)!;
  final settings = context.read<SettingsProvider>().settings;
  final messenger = ScaffoldMessenger.of(context);
  final isRtl = Directionality.of(context) == TextDirection.rtl;
  final labels = ReceiptLabels(
    saleTitle: l10n.sale,
    total: l10n.cartTotal,
    received: l10n.received,
    change: l10n.change,
    other: l10n.other,
  );

  String? path;
  try {
    path = await ReceiptService().generateReceipt(
      sale,
      settings,
      labels,
      isRtl: isRtl,
    );
  } catch (_) {
    path = null;
  }
  if (!context.mounted) return;
  if (path == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.error)));
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.receiptSaved)));
  Share.shareXFiles([XFile(path)], text: l10n.receipt);
}
