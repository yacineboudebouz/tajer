import 'package:flutter/material.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/sale.dart';
import '../../l10n/app_localizations.dart';
import '../../services/receipt_share.dart';
import '../../widgets/common/staggered_entrance.dart';
import 'sale_detail_screen.dart';

class SalesDayGroup extends StatelessWidget {
  final String dateLabel;
  final List<Sale> sales;
  final String Function(double) formatCurrency;

  const SalesDayGroup({
    super.key,
    required this.dateLabel,
    required this.sales,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            dateLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        for (var index = 0; index < sales.length; index++)
          StaggeredEntrance(
            index: index,
            child: SaleHistoryTile(
              sale: sales[index],
              formatCurrency: formatCurrency,
            ),
          ),
      ],
    );
  }
}

class SaleHistoryTile extends StatelessWidget {
  final Sale sale;
  final String Function(double) formatCurrency;

  const SaleHistoryTile({
    super.key,
    required this.sale,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          l10n.saleNumber(sale.saleNumber),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(l10n.itemsCount(sale.items.length)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatCurrency(sale.totalAmount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(AppIcons.share),
              tooltip: l10n.shareReceipt,
              onPressed: () => shareReceipt(context, sale),
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          fadeSlideRoute((_) => SaleDetailScreen(sale: sale)),
        ),
      ),
    );
  }
}

class SalesPageLoadingIndicator extends StatelessWidget {
  const SalesPageLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
