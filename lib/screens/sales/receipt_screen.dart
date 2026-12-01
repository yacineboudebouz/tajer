import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/tajer_app_bar.dart';

class ReceiptScreen extends StatelessWidget {
  final Sale sale;

  const ReceiptScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<SettingsProvider>().settings;
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Scaffold(
      appBar: TajerAppBar(title: Text(l10n.receipt)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: _ReceiptCard(
              sale: sale,
              shopName: settings.shopName.isNotEmpty
                  ? settings.shopName
                  : 'Tajer',
              shopAddress: settings.shopAddress,
              shopPhone: settings.shopPhone,
              footer: settings.receiptFooter,
              formatCurrency: formatCurrency,
              saleTitle: l10n.sale,
              totalLabel: l10n.cartTotal,
              receivedLabel: l10n.received,
              changeLabel: l10n.change,
              otherLabel: l10n.other,
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.done),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => shareReceipt(context, sale),
                  icon: const Icon(AppIcons.share),
                  label: Text(l10n.shareReceipt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  final Sale sale;
  final String shopName;
  final String shopAddress;
  final String shopPhone;
  final String footer;
  final String Function(double) formatCurrency;
  final String saleTitle;
  final String totalLabel;
  final String receivedLabel;
  final String changeLabel;
  final String otherLabel;

  const _ReceiptCard({
    required this.sale,
    required this.shopName,
    required this.shopAddress,
    required this.shopPhone,
    required this.footer,
    required this.formatCurrency,
    required this.saleTitle,
    required this.totalLabel,
    required this.receivedLabel,
    required this.changeLabel,
    required this.otherLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date =
        '${sale.createdAt.day}/${sale.createdAt.month}/${sale.createdAt.year} '
        '${sale.createdAt.hour}:${sale.createdAt.minute.toString().padLeft(2, '0')}';
    final regularItems = sale.items.where((item) => !item.isOtherAmount);
    final otherItems = sale.items.where((item) => item.isOtherAmount).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              shopName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (shopAddress.isNotEmpty)
              Text(
                shopAddress,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            if (shopPhone.isNotEmpty)
              Text(
                shopPhone,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            const Divider(),
            Text(
              '$saleTitle #${sale.saleNumber}',
              style: theme.textTheme.bodyMedium,
            ),
            Text(date, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            const Divider(),
            for (final item in regularItems)
              _ItemLine(item: item, formatCurrency: formatCurrency),
            if (otherItems.isNotEmpty)
              _OtherItemLine(
                items: otherItems,
                label: otherLabel,
                formatCurrency: formatCurrency,
              ),
            const Divider(),
            _TotalLine(
              label: totalLabel,
              value: formatCurrency(sale.totalAmount),
              bold: true,
            ),
            _TotalLine(
              label: receivedLabel,
              value: formatCurrency(sale.receivedAmount),
            ),
            _TotalLine(
              label: changeLabel,
              value: formatCurrency(sale.changeAmount),
            ),
            if (footer.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                footer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemLine extends StatelessWidget {
  final SaleItem item;
  final String Function(double) formatCurrency;

  const _ItemLine({required this.item, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.productName}  x${item.quantity}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  formatCurrency(item.unitPrice),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            formatCurrency(item.subtotal),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtherItemLine extends StatelessWidget {
  final List<SaleItem> items;
  final String label;
  final String Function(double) formatCurrency;

  const _OtherItemLine({
    required this.items,
    required this.label,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final equation = items
        .map((item) => formatCurrency(item.unitPrice))
        .join(' + ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium),
                Text(equation, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text(
            formatCurrency(total),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _TotalLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
