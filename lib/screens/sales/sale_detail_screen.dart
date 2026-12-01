import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_icons.dart';
import '../../l10n/app_localizations.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../../providers/settings_provider.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/tajer_app_bar.dart';

class SaleDetailScreen extends StatelessWidget {
  final Sale sale;

  const SaleDetailScreen({super.key, required this.sale});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Scaffold(
      appBar: TajerAppBar(title: Text(l10n.saleDetails)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.saleNumber(sale.saleNumber),
                          style: theme.textTheme.titleLarge,
                        ),
                        Chip(
                          label: Text(sale.status.name),
                          backgroundColor: theme.colorScheme.primaryContainer,
                        ),
                      ],
                    ),
                    const Divider(),
                    _InfoRow(
                      label: l10n.saleDate,
                      value:
                          '${sale.createdAt.day}/${sale.createdAt.month}/${sale.createdAt.year}',
                    ),
                    _InfoRow(
                      label: l10n.saleTime,
                      value:
                          '${sale.createdAt.hour}:${sale.createdAt.minute.toString().padLeft(2, '0')}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.saleItems, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _SaleItemsCard(items: sale.items, formatCurrency: formatCurrency),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _TotalRow(label: l10n.cartTotal, value: sale.totalAmount),
                    const SizedBox(height: 8),
                    _TotalRow(label: l10n.received, value: sale.receivedAmount),
                    const Divider(),
                    _TotalRow(
                      label: l10n.change,
                      value: sale.changeAmount,
                      isHighlighted: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => shareReceipt(context, sale),
              icon: const Icon(AppIcons.share),
              label: Text(l10n.shareReceipt),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaleItemsCard extends StatelessWidget {
  final List<SaleItem> items;
  final String Function(double) formatCurrency;

  const _SaleItemsCard({required this.items, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final regularItems = items.where((item) => !item.isOtherAmount).toList();
    final otherItems = items.where((item) => item.isOtherAmount).toList();
    final itemCount = regularItems.length + (otherItems.isEmpty ? 0 : 1);

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == regularItems.length && otherItems.isNotEmpty) {
            return _OtherSaleItem(
              items: otherItems,
              formatCurrency: formatCurrency,
            );
          }
          return _SaleItemRow(
            item: regularItems[index],
            formatCurrency: formatCurrency,
          );
        },
      ),
    );
  }
}

class _SaleItemRow extends StatelessWidget {
  final SaleItem item;
  final String Function(double) formatCurrency;

  const _SaleItemRow({required this.item, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      title: Text(item.productName),
      subtitle: Text('${item.quantity} x ${formatCurrency(item.unitPrice)}'),
      trailing: Text(
        formatCurrency(item.subtotal),
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _OtherSaleItem extends StatelessWidget {
  final List<SaleItem> items;
  final String Function(double) formatCurrency;

  const _OtherSaleItem({required this.items, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final equation = items
        .map((item) => formatCurrency(item.unitPrice))
        .join(' + ');

    return ListTile(
      leading: const Icon(AppIcons.otherAmount),
      title: Text(l10n.other),
      subtitle: Text(equation),
      trailing: Text(
        formatCurrency(total),
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isHighlighted;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isHighlighted
              ? theme.textTheme.titleMedium
              : theme.textTheme.bodyLarge,
        ),
        Text(
          formatCurrency(value),
          style: isHighlighted
              ? theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                )
              : theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}
